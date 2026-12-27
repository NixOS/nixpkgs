use std::cell::RefCell;
use std::collections::HashMap;
use std::os::unix::fs::PermissionsExt;
use std::path::{Path, PathBuf};
use std::rc::Rc;
use std::str::FromStr;

use anyhow::Context;
use dbus::blocking::stdintf::org_freedesktop_dbus::Properties;
use dbus::blocking::LocalConnection;
use dbus::Message;

use crate::action::{Action, MigrationAction};
use crate::systemd::dbus_utils::{
    block_on_jobs, get_active_units, systemd1_proxy, Job, DBUS_PROCESS_TIME,
};
use crate::systemd::scope::UnitScope;
use crate::systemd::systemd_manager::{
    OrgFreedesktopSystemd1Manager, OrgFreedesktopSystemd1ManagerJobRemoved,
};
use crate::systemd::unit_diff::{filter_units, map_from_list_file};
use crate::systemd::unit_file::parse_unit;
use crate::systemd::{collect_unit_changes, loaded_from};
use crate::utils::{die, remove_file_if_exists, required_env};
use crate::ACTION;

/// Performs switch-to-configuration functionality for a single non-root user
pub fn do_user_switch(parent_exe: String) -> anyhow::Result<()> {
    if Path::new(&parent_exe)
        != Path::new("/proc/self/exe")
            .canonicalize()
            .context("Failed to get full path to current executable")?
            .as_path()
    {
        eprintln!(
            r#"This program is not meant to be called from outside of switch-to-configuration."#
        );
        die();
    }

    let toplevel = PathBuf::from(required_env("TOPLEVEL")?);
    let old_toplevel = PathBuf::from(required_env("OLD_TOPLEVEL")?);
    let action = Action::from_str(&required_env("NIXOS_ACTION")?)?;
    let action = ACTION.get_or_init(|| action);
    let dry_run = *action == Action::DryActivate;

    let scope = UnitScope::User;
    let list_dir = scope.list_dir();
    std::fs::create_dir_all(&list_dir)
        .with_context(|| format!("Failed to create {}", list_dir.display()))?;
    let perms = std::fs::Permissions::from_mode(0o700);
    std::fs::set_permissions(&list_dir, perms)
        .with_context(|| format!("Failed to set permissions on {}", list_dir.display()))?;
    let start_list = scope.start_list_file();
    let restart_list = scope.restart_list_file();
    let reload_list = scope.reload_list_file();

    let dbus_conn = LocalConnection::new_session().context("Failed to open dbus connection")?;
    let systemd = systemd1_proxy(&dbus_conn);

    systemd
        .subscribe()
        .context("Failed to subscribe to systemd dbus messages")?;

    let submitted_jobs = Rc::new(RefCell::new(HashMap::new()));
    let finished_jobs: Rc<RefCell<HashMap<dbus::Path, (String, Job, String)>>> =
        Rc::new(RefCell::new(HashMap::new()));
    let nixos_activation_done = Rc::new(RefCell::new(false));

    let _submitted_jobs = submitted_jobs.clone();
    let _finished_jobs = finished_jobs.clone();
    let _nixos_activation_done = nixos_activation_done.clone();
    let jobs_token = systemd
        .match_signal(
            move |signal: OrgFreedesktopSystemd1ManagerJobRemoved,
                  _: &LocalConnection,
                  _: &Message| {
                if signal.unit.as_str() == "nixos-activation.service" {
                    *_nixos_activation_done.borrow_mut() = true;
                }
                if let Some(old) = _submitted_jobs.borrow_mut().remove(&signal.job) {
                    _finished_jobs
                        .borrow_mut()
                        .insert(signal.job, (signal.unit, old, signal.result));
                }
                true
            },
        )
        .context("Failed to add signal match for systemd removed jobs")?;

    // Plan the user unit changes before touching anything. By the time this
    // child runs, /etc (and /run/current-system) have already been switched to
    // the new configuration. The parent captured the old toplevel path before
    // activation and passed it to us so we can still compare old vs new.
    let mut units_to_stop = HashMap::new();
    let mut units_to_skip = HashMap::new();
    let mut units_to_filter = HashMap::new();

    // Seed from any previous interrupted run so that we continue where we left
    // off, like the system scope does.
    let mut units_to_start = map_from_list_file(&start_list);
    let mut units_to_restart = map_from_list_file(&restart_list);
    let mut units_to_reload = map_from_list_file(&reload_list);

    let current_active_units = get_active_units(&systemd)?;

    let old_unit_dir = old_toplevel.join(scope.etc_dir());
    let new_unit_dir = toplevel.join(scope.etc_dir());

    // Determine $XDG_CONFIG_HOME/systemd/user from the user manager's own
    // environment (we are spawned with env_clear()).
    let user_config_unit_dir: Option<PathBuf> = match systemd.environment() {
        Err(err) => {
            log::debug!("Failed to read user manager environment: {err}");
            None
        }
        Ok(env) => {
            let lookup = |key: &str| {
                env.iter().find_map(|kv| {
                    kv.strip_prefix(key)
                        .and_then(|rest| rest.strip_prefix('='))
                        .filter(|v| Path::new(v).is_absolute())
                        .map(PathBuf::from)
                })
            };
            let config_home =
                lookup("XDG_CONFIG_HOME").or_else(|| lookup("HOME").map(|h| h.join(".config")));
            if config_home.is_none() {
                log::debug!(
                    "Neither $XDG_CONFIG_HOME nor $HOME is set in the user manager's environment"
                );
            }
            config_home.map(|config_home| config_home.join("systemd/user"))
        }
    };

    if user_config_unit_dir.is_none() {
        log::debug!(
            "Could not determine $XDG_CONFIG_HOME/systemd/user; \
             units shadowed by ~/.config will not be considered for migration"
        );
    }

    // Units active from a non-/etc location that the new generation defines
    // in /etc/systemd/user. Pass 1 skips these (FragmentPath filter); pass 2
    // brings the /etc definition into effect once /etc has won. Two cases:
    //   * ~/.config/systemd/user (home-manager): shadows /etc, so wait for
    //     the per-user activation (sd-switch) to remove its copy.
    //   * anywhere else outside /etc ($XDG_DATA_HOME, $XDG_DATA_DIRS, ...):
    //     /etc outranks these, so only act when /etc is gaining the unit;
    //     if the previous generation already had it, leave it alone.
    //     Self-aliased units (see `loaded_from`) count as /etc.
    // Pass 2's `now_etc` check verifies /etc actually won before acting.
    let migration_candidates: Vec<String> = current_active_units
        .iter()
        .filter(|(unit, _)| new_unit_dir.join(unit).exists())
        .filter(|(unit, unit_state)| {
            let Ok(fragment_path) = unit_state
                .proxy
                .get::<String>("org.freedesktop.systemd1.Unit", "FragmentPath")
            else {
                return false;
            };
            // Handled by pass 1.
            if loaded_from(&fragment_path, scope, &old_toplevel) {
                return false;
            }
            let fragment_parent = Path::new(&fragment_path).parent();

            // Loaded from ~/.config/systemd/user, which shadows /etc.
            if let Some(dir) = &user_config_unit_dir {
                if fragment_parent == Some(dir.as_path()) {
                    return true;
                }
            }

            // Elsewhere: only act if /etc is gaining the unit this switch.
            !old_unit_dir.join(unit).exists()
        })
        .map(|(unit, _)| unit.clone())
        .collect();

    collect_unit_changes(
        &toplevel,
        scope,
        &old_toplevel,
        &new_unit_dir,
        &current_active_units,
        &mut units_to_stop,
        &mut units_to_start,
        &mut units_to_reload,
        &mut units_to_restart,
        &mut units_to_skip,
        &mut units_to_filter,
    )?;

    // Restarted unconditionally below; don't list it as skipped.
    units_to_skip.remove("nixos-activation.service");

    let print_units = |verb: &str, units: &HashMap<String, ()>| {
        if units.is_empty() {
            return;
        }
        let mut names: Vec<&str> = units.keys().map(String::as_str).collect();
        names.sort_by_key(|n| n.to_lowercase());
        eprintln!("{verb} the following user units: {}", names.join(", "));
    };

    if dry_run {
        print_units("would stop", &units_to_stop);
        if !units_to_skip.is_empty() {
            print_units("would NOT restart", &units_to_skip);
        }
        print_units("would reload", &units_to_reload);
        print_units("would restart", &units_to_restart);
        print_units(
            "would start",
            &filter_units(&units_to_filter, &units_to_start),
        );
        return Ok(());
    }

    let mut exit_code = 0;

    // Stop units before reexec so that ExecStop runs with the old definition.
    print_units("stopping", &units_to_stop);
    for unit in units_to_stop.keys() {
        if let Ok(job_path) = systemd.stop_unit(unit, "replace") {
            submitted_jobs.borrow_mut().insert(job_path, Job::Stop);
        }
    }
    block_on_jobs(&dbus_conn, &submitted_jobs)?;

    if !units_to_skip.is_empty() {
        print_units("NOT restarting", &units_to_skip);
    }

    // The systemd user session seems to not send a Reloaded signal, so we don't have anything to
    // wait on here.
    _ = systemd.reexecute();

    // Reset failed and reload so that subsequent starts use the new unit files.
    _ = systemd.reset_failed();
    _ = systemd.reload();

    print_units("reloading", &units_to_reload);
    for unit in units_to_reload.keys() {
        match systemd.reload_unit(unit, "replace") {
            Ok(job_path) => {
                submitted_jobs.borrow_mut().insert(job_path, Job::Reload);
            }
            Err(err) => {
                eprintln!("Failed to reload user unit {unit}: {err}");
                exit_code = 4;
            }
        }
    }
    block_on_jobs(&dbus_conn, &submitted_jobs)?;
    remove_file_if_exists(&reload_list)
        .with_context(|| format!("Failed to remove {}", reload_list.display()))?;

    print_units("restarting", &units_to_restart);
    for unit in units_to_restart.keys() {
        match systemd.restart_unit(unit, "replace") {
            Ok(job_path) => {
                submitted_jobs.borrow_mut().insert(job_path, Job::Restart);
            }
            Err(err) => {
                eprintln!("Failed to restart user unit {unit}: {err}");
                exit_code = 4;
            }
        }
    }
    block_on_jobs(&dbus_conn, &submitted_jobs)?;
    remove_file_if_exists(&restart_list)
        .with_context(|| format!("Failed to remove {}", restart_list.display()))?;

    let start_filtered = filter_units(&units_to_filter, &units_to_start);
    print_units("starting", &start_filtered);
    for unit in units_to_start.keys() {
        match systemd.start_unit(unit, "replace") {
            Ok(job_path) => {
                submitted_jobs.borrow_mut().insert(job_path, Job::Start);
            }
            Err(err) => {
                eprintln!("Failed to start user unit {unit}: {err}");
                exit_code = 4;
            }
        }
    }
    block_on_jobs(&dbus_conn, &submitted_jobs)?;
    remove_file_if_exists(&start_list)
        .with_context(|| format!("Failed to remove {}", start_list.display()))?;

    // Run per-user activation (home-manager etc.) after NixOS-level user units
    // have been brought up to date. This matches the system → user layering.
    // Toplevels with system.activatable = false do not ship this unit; mirror
    // the system scope's tolerance for a missing activate script.
    if new_unit_dir.join("nixos-activation.service").exists() {
        eprintln!("restarting the following user units: nixos-activation.service");
        match systemd.restart_unit("nixos-activation.service", "replace") {
            Ok(_) => {
                log::debug!("waiting for nixos activation to finish");
                while !*nixos_activation_done.borrow() {
                    _ = dbus_conn
                        .process(DBUS_PROCESS_TIME)
                        .context("Failed to process dbus messages")?;
                }
            }
            Err(err) => {
                eprintln!("Failed to restart nixos-activation.service: {err}");
                exit_code = 4;
            }
        }
    }

    // Second pass: handle units that migrated from another manager to NixOS.
    // The per-user activation may have removed ~/.config/systemd/user/<unit>
    // and stopped it (sd-switch); now that the /etc copy is no longer
    // shadowed, take ownership.
    if !migration_candidates.is_empty() {
        // Ensure systemd's view reflects any unit-file removals done by the
        // per-user activation, in case it did not daemon-reload itself.
        _ = systemd.reload();

        let active_after = get_active_units(&systemd)?;

        let mut to_reload = HashMap::new();
        let mut to_restart = HashMap::new();
        let mut to_start = HashMap::new();
        let mut to_skip = HashMap::new();

        for unit in &migration_candidates {
            // Honour X-* directives so reloadIfChanged/restartIfChanged hold.
            let new_unit_file = new_unit_dir.join(unit);
            let new_unit_info = parse_unit(&new_unit_file, &new_unit_file)?;

            let action = match active_after.get(unit) {
                Some(unit_state) => {
                    // Only act if /etc now wins (i.e. the higher-priority
                    // copy is gone). Read errors are treated as "leave alone".
                    let now_etc = unit_state
                        .proxy
                        .get("org.freedesktop.systemd1.Unit", "FragmentPath")
                        .map(|p: String| loaded_from(&p, scope, &toplevel))
                        .unwrap_or(false);
                    if !now_etc {
                        // Still shadowed (or read error); leave it alone.
                        continue;
                    }
                    MigrationAction::for_active_unit(unit, &new_unit_info)
                }
                // Stopped by the previous manager; start the /etc copy.
                None => MigrationAction::for_stopped_unit(&new_unit_info),
            };
            match action {
                MigrationAction::Skip => to_skip.insert(unit.clone(), ()),
                MigrationAction::Reload => to_reload.insert(unit.clone(), ()),
                MigrationAction::Restart => to_restart.insert(unit.clone(), ()),
                MigrationAction::Start => to_start.insert(unit.clone(), ()),
            };
        }

        // Re-start active targets so any other newly-unmasked dependencies are
        // pulled in as well.
        for unit in units_to_start.keys() {
            if unit.ends_with(".target") {
                to_start.insert(unit.clone(), ());
            }
        }

        if !to_skip.is_empty() {
            print_units("NOT restarting (post-activation)", &to_skip);
        }

        print_units("reloading (post-activation)", &to_reload);
        for unit in to_reload.keys() {
            match systemd.reload_unit(unit, "replace") {
                Ok(job_path) => {
                    submitted_jobs.borrow_mut().insert(job_path, Job::Reload);
                }
                Err(err) => {
                    eprintln!("Failed to reload user unit {unit}: {err}");
                    exit_code = 4;
                }
            }
        }
        block_on_jobs(&dbus_conn, &submitted_jobs)?;

        print_units("restarting (post-activation)", &to_restart);
        for unit in to_restart.keys() {
            match systemd.restart_unit(unit, "replace") {
                Ok(job_path) => {
                    submitted_jobs.borrow_mut().insert(job_path, Job::Restart);
                }
                Err(err) => {
                    eprintln!("Failed to restart user unit {unit}: {err}");
                    exit_code = 4;
                }
            }
        }
        block_on_jobs(&dbus_conn, &submitted_jobs)?;

        let to_start_filtered = filter_units(&units_to_filter, &to_start);
        print_units("starting (post-activation)", &to_start_filtered);
        for unit in to_start.keys() {
            match systemd.start_unit(unit, "replace") {
                Ok(job_path) => {
                    submitted_jobs.borrow_mut().insert(job_path, Job::Start);
                }
                Err(err) => {
                    eprintln!("Failed to start user unit {unit}: {err}");
                    exit_code = 4;
                }
            }
        }
        block_on_jobs(&dbus_conn, &submitted_jobs)?;
    }

    let finished = finished_jobs.borrow();
    let mut failed_units = Vec::new();
    for (unit, job, result) in finished.values() {
        if matches!(result.as_str(), "timeout" | "failed" | "dependency") {
            eprintln!("Failed to {job} user unit {unit}");
            failed_units.push(unit.as_str());
            exit_code = 4;
        }
    }
    if !failed_units.is_empty() {
        failed_units.sort_by_key(|name| name.to_lowercase());
        eprintln!(
            "warning: the following user units failed: {}\n\
             See `systemctl --user status {}` for details.",
            failed_units.join(", "),
            failed_units.join(" "),
        );
    }

    dbus_conn
        .remove_match(jobs_token)
        .context("Failed to remove jobs token")?;

    std::process::exit(exit_code);
}
