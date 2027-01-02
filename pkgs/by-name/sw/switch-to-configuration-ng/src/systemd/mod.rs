pub mod dbus_utils;
pub mod scope;
pub mod unit_diff;
pub mod unit_file;

extern crate dbus as dbus_crate;

use std::collections::HashMap;
use std::path::Path;

use anyhow::Result;
use dbus::blocking::stdintf::org_freedesktop_dbus::Properties;
use dbus_utils::UnitState;
use scope::UnitScope;
use unit_diff::{compare_units, handle_modified_unit, record_unit, UnitComparison};
use unit_file::{
    parse_systemd_bool, parse_unit, unit_dropin_glob, unit_file_state, UnitFileState,
    TEMPLATE_UNIT_RE, UNIT_NAME_RE,
};

use crate::utils::path_in_toplevel;

pub mod systemd_manager {
    #![allow(non_upper_case_globals)]
    #![allow(non_camel_case_types)]
    #![allow(non_snake_case)]
    #![allow(unused)]
    #![allow(clippy::all)]
    include!(concat!(env!("OUT_DIR"), "/systemd_manager.rs"));
}

pub mod logind_manager {
    #![allow(non_upper_case_globals)]
    #![allow(non_camel_case_types)]
    #![allow(non_snake_case)]
    #![allow(unused)]
    #![allow(clippy::all)]
    include!(concat!(env!("OUT_DIR"), "/logind_manager.rs"));
}

/// Iterate over currently active units in the given scope, compare the unit
/// file in `old_toplevel` against the one in `new_unit_dir`, and populate the
/// action maps accordingly.
///
/// Units that are not `loaded_from` `old_toplevel` are skipped, e.g. generated
/// units and user units shadowed by home-manager.
///
/// `old_toplevel` and `new_unit_dir` are taken explicitly rather than derived
/// from the scope because by the time the user-scope child runs, /etc has
/// already been switched to the new configuration, so the caller must supply
/// a captured reference to the pre-switch toplevel.
pub fn collect_unit_changes(
    toplevel: &Path,
    scope: UnitScope,
    old_toplevel: &Path,
    new_unit_dir: &Path,
    current_active_units: &HashMap<String, UnitState>,
    units_to_stop: &mut HashMap<String, ()>,
    units_to_start: &mut HashMap<String, ()>,
    units_to_reload: &mut HashMap<String, ()>,
    units_to_restart: &mut HashMap<String, ()>,
    units_to_skip: &mut HashMap<String, ()>,
    units_to_filter: &mut HashMap<String, ()>,
) -> Result<()> {
    let old_unit_dir = &old_toplevel.join(scope.etc_dir());
    let start_list = scope.start_list_file();
    let reload_list = scope.reload_list_file();

    for (unit, unit_state) in current_active_units {
        // Don't touch units that are not loaded from the NixOS-managed
        // directory. For system scope this skips generator output; for user
        // scope it additionally skips units shadowed by ~/.config/systemd/user.
        if !unit_state
            .proxy
            .get("org.freedesktop.systemd1.Unit", "FragmentPath")
            .map(|fragment_path: String| loaded_from(&fragment_path, scope, old_toplevel))
            .unwrap_or_default()
        {
            continue;
        }

        let current_unit_file = old_unit_dir.join(unit);
        let new_unit_file = new_unit_dir.join(unit);

        let mut base_unit = unit.clone();
        let mut current_base_unit_file = current_unit_file.clone();
        let mut new_base_unit_file = new_unit_file.clone();
        let mut dropins_removed = false;

        // Detect template instances
        if let Some((Some(template_name), Some(template_instance))) =
            TEMPLATE_UNIT_RE.captures(unit).map(|captures| {
                (
                    captures.get(1).map(|c| c.as_str()),
                    captures.get(2).map(|c| c.as_str()),
                )
            })
        {
            if !current_unit_file.exists() && !new_unit_file.exists() {
                base_unit = format!("{template_name}@.{template_instance}");
                current_base_unit_file = old_unit_dir.join(&base_unit);
                new_base_unit_file = new_unit_dir.join(&base_unit);

                // Handle instances defined as drop-ins. When the unit is
                // disabled, the override files will be a symlink to
                // /dev/null instead.

                // The instance was NixOS-managed in the old generation iff
                // at least one current drop-in is a real file (not masked).
                let mut currently_managed = false;
                for entry in unit_dropin_glob(&current_unit_file)?.flatten() {
                    if unit_file_state(&entry)? == UnitFileState::Present {
                        currently_managed = true;
                        break;
                    }
                }

                // If the instance was managed before, check whether it
                // still is: gone iff no new drop-ins remain (or all are
                // masked to /dev/null).
                if currently_managed {
                    dropins_removed = true;
                    for entry in unit_dropin_glob(&new_unit_file)?.flatten() {
                        if unit_file_state(&entry)? == UnitFileState::Present {
                            dropins_removed = false;
                            break;
                        }
                    }
                }
            }
        }

        let mut base_name = base_unit.as_str();
        if let Some(Some(new_base_name)) = UNIT_NAME_RE
            .captures(&base_unit)
            .map(|capture| capture.get(1).map(|first| first.as_str()))
        {
            base_name = new_base_name;
        }

        if current_base_unit_file.exists()
            && (unit_state.state == "active" || unit_state.state == "activating")
        {
            // Account for template unit instances where overrideStrategy == "asDropin"
            // whilst also allowing manual instances to keep running.
            if dropins_removed || unit_file_state(&new_base_unit_file)?.is_gone() {
                let current_unit_info = parse_unit(&current_unit_file, &current_base_unit_file)?;
                if parse_systemd_bool(Some(&current_unit_info), "Unit", "X-StopOnRemoval", true) {
                    _ = units_to_stop.insert(unit.to_string(), ());
                }
            } else if unit.ends_with(".target") {
                let new_unit_info = parse_unit(&new_unit_file, &new_base_unit_file)?;

                // Cause all active target units to be restarted below. This should start most
                // changed units we stop here as well as any new dependencies (including new mounts
                // and swap devices).  FIXME: the suspend target is sometimes active after the
                // system has resumed, which probably should not be the case.  Just ignore it.
                if !(matches!(
                    unit.as_str(),
                    "suspend.target" | "hibernate.target" | "hybrid-sleep.target"
                ) || parse_systemd_bool(
                    Some(&new_unit_info),
                    "Unit",
                    "RefuseManualStart",
                    false,
                ) || parse_systemd_bool(
                    Some(&new_unit_info),
                    "Unit",
                    "X-OnlyManualStart",
                    false,
                )) {
                    units_to_start.insert(unit.to_string(), ());
                    record_unit(&start_list, unit);
                    // Don't spam the user with target units that always get started.
                    if std::env::var("STC_DISPLAY_ALL_UNITS").as_deref() != Ok("1") {
                        units_to_filter.insert(unit.to_string(), ());
                    }
                }

                // Stop targets that have X-StopOnReconfiguration set. This is necessary to respect
                // dependency orderings involving targets: if unit X starts after target Y and
                // target Y starts after unit Z, then if X and Z have both changed, then X should
                // be restarted after Z.  However, if target Y is in the "active" state, X and Z
                // will be restarted at the same time because X's dependency on Y is already
                // satisfied.  Thus, we need to stop Y first. Stopping a target generally has no
                // effect on other units (unless there is a PartOf dependency), so this is just a
                // bookkeeping thing to get systemd to do the right thing.
                if parse_systemd_bool(
                    Some(&new_unit_info),
                    "Unit",
                    "X-StopOnReconfiguration",
                    false,
                ) {
                    units_to_stop.insert(unit.to_string(), ());
                }
            } else {
                let current_unit_info = parse_unit(&current_unit_file, &current_base_unit_file)?;
                let new_unit_info = parse_unit(&new_unit_file, &new_base_unit_file)?;
                match compare_units(&current_unit_info, &new_unit_info) {
                    UnitComparison::UnequalNeedsRestart => {
                        handle_modified_unit(
                            toplevel,
                            scope,
                            unit,
                            base_name,
                            &new_unit_file,
                            &new_base_unit_file,
                            Some(&new_unit_info),
                            current_active_units,
                            units_to_stop,
                            units_to_start,
                            units_to_reload,
                            units_to_restart,
                            units_to_skip,
                        )?;
                    }
                    UnitComparison::UnequalNeedsReload if !units_to_restart.contains_key(unit) => {
                        units_to_reload.insert(unit.clone(), ());
                        record_unit(&reload_list, unit);
                    }
                    _ => {}
                }
            }
        }
    }

    Ok(())
}

/// Whether the unit that systemd loaded from `fragment_path` is the one that
/// `toplevel` defines in the scope's unit directory.
///
/// Usually `fragment_path` is simply in that directory. The exception is when
/// systemd's search path also contains the directory that the /etc symlink
/// points into, for example:
///   /etc/systemd/user/foo.service -> $pkg/share/systemd/user/foo.service
///   /etc/profiles/per-user/alice/share/systemd/user -> $pkg/share/systemd/user
/// systemd then ignores the first symlink as an alias of foo.service to itself,
/// and loads foo.service from the profile.
///
/// A symlink to the same file in ~/.config/systemd/user does not count, because
/// it shadows the unit in /etc.
pub fn loaded_from(fragment_path: &str, scope: UnitScope, toplevel: &Path) -> bool {
    let fragment_path = Path::new(fragment_path);
    if fragment_path.starts_with(scope.current_dir()) {
        return true;
    }
    let Some(name) = fragment_path.file_name() else {
        return false;
    };
    let unit_dir = toplevel.join(scope.etc_dir());
    // systemd only looks at the immediate symlink target
    let Ok(target) = unit_dir.join(name).read_link() else {
        return false;
    };
    let target = unit_dir.join(target);
    if target.file_name() != Some(name) {
        return false;
    }
    let fragment = path_in_toplevel(toplevel, fragment_path);
    match (
        target.parent().map(Path::canonicalize),
        fragment.parent().map(Path::canonicalize),
    ) {
        (Some(Ok(target_dir)), Some(Ok(fragment_dir))) => target_dir == fragment_dir,
        _ => false,
    }
}

#[cfg(test)]
mod tests {

    use std::os::unix::fs::symlink;
    use std::path::{Path, PathBuf};

    struct TempDir(PathBuf);

    impl TempDir {
        fn new(test_name: &str) -> Self {
            let path = std::env::temp_dir().join(format!("stc-{test_name}-{}", std::process::id()));
            std::fs::create_dir_all(&path).unwrap();
            Self(path.canonicalize().unwrap())
        }

        fn dir(&self, path: &str) -> PathBuf {
            let dir = self.0.join(path);
            std::fs::create_dir_all(&dir).unwrap();
            dir
        }
    }

    impl Drop for TempDir {
        fn drop(&mut self) {
            _ = std::fs::remove_dir_all(&self.0);
        }
    }

    fn loaded_from_user_dir(fragment: &Path, toplevel: &Path) -> bool {
        super::loaded_from(
            fragment.to_str().unwrap(),
            super::scope::UnitScope::User,
            toplevel,
        )
    }

    #[test]
    fn loaded_from_live_unit_dir() {
        assert!(loaded_from_user_dir(
            Path::new("/etc/systemd/user/foo.service"),
            Path::new("/nonexistent")
        ));
    }

    #[test]
    fn loaded_from_self_alias_in_profile() {
        let tmp = TempDir::new("self-alias");
        let toplevel = tmp.dir("toplevel");
        let unit_dir = tmp.dir("toplevel/etc/systemd/user");
        let package_units = tmp.dir("package/share/systemd/user");
        std::fs::write(package_units.join("foo.service"), "").unwrap();
        symlink(
            "../../share/systemd/user",
            tmp.dir("package/lib/systemd").join("user"),
        )
        .unwrap();
        symlink(
            tmp.0.join("package/lib/systemd/user/foo.service"),
            unit_dir.join("foo.service"),
        )
        .unwrap();
        symlink(
            &package_units,
            tmp.dir("toplevel/etc/profiles/per-user/alice/share/systemd")
                .join("user"),
        )
        .unwrap();
        let profile_dir = Path::new("/etc/profiles/per-user/alice/share/systemd/user");

        assert!(loaded_from_user_dir(
            &profile_dir.join("foo.service"),
            &toplevel
        ));

        assert!(!loaded_from_user_dir(
            &profile_dir.join("missing.service"),
            &toplevel
        ));
    }

    #[test]
    fn loaded_from_home_symlink_to_same_file() {
        let tmp = TempDir::new("home-symlink");
        let toplevel = tmp.dir("toplevel");
        let unit_dir = tmp.dir("toplevel/etc/systemd/user");
        let home_unit = tmp.dir("home/.config/systemd/user").join("foo.service");
        let package_unit = tmp.dir("package/lib/systemd/user").join("foo.service");
        std::fs::write(&package_unit, "").unwrap();
        symlink(&package_unit, unit_dir.join("foo.service")).unwrap();
        symlink(&package_unit, &home_unit).unwrap();

        assert!(!loaded_from_user_dir(&home_unit, &toplevel));
    }
}
