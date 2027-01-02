#![deny(clippy::all)]
#![allow(clippy::too_many_arguments)]
#![allow(clippy::type_complexity)]

use std::{
    cell::RefCell,
    collections::HashMap,
    io::{BufRead, Read, Write},
    os::unix::fs::{MetadataExt, PermissionsExt},
    os::unix::process::CommandExt,
    path::{Path, PathBuf},
    rc::Rc,
    str::FromStr,
    sync::{LazyLock, OnceLock},
    time::Duration,
};

use anyhow::{anyhow, bail, Context, Result};
use dbus::{
    blocking::{stdintf::org_freedesktop_dbus::Properties, LocalConnection, Proxy},
    Message,
};
use glob::glob;
use ini::{Ini, ParseOption};
use log::LevelFilter;
use nix::{
    fcntl::{Flock, FlockArg, OFlag},
    sys::{
        signal::{self, SigHandler, Signal},
        stat::Mode,
    },
};
use regex::Regex;
use syslog::Facility;

mod systemd_manager {
    #![allow(non_upper_case_globals)]
    #![allow(non_camel_case_types)]
    #![allow(non_snake_case)]
    #![allow(unused)]
    #![allow(clippy::all)]
    include!(concat!(env!("OUT_DIR"), "/systemd_manager.rs"));
}

mod logind_manager {
    #![allow(non_upper_case_globals)]
    #![allow(non_camel_case_types)]
    #![allow(non_snake_case)]
    #![allow(unused)]
    #![allow(clippy::all)]
    include!(concat!(env!("OUT_DIR"), "/logind_manager.rs"));
}

use crate::systemd_manager::OrgFreedesktopSystemd1Manager;
use crate::{
    logind_manager::OrgFreedesktopLogin1Manager,
    systemd_manager::{
        OrgFreedesktopSystemd1ManagerJobRemoved, OrgFreedesktopSystemd1ManagerReloading,
    },
};

type UnitInfo = HashMap<String, HashMap<String, Vec<String>>>;

const SYSINIT_REACTIVATION_TARGET: &str = "sysinit-reactivation.target";

// To be robust against interruption, record what units need to be started etc. We read these files
// again every time this program starts to make sure we continue where the old (interrupted) script
// left off.
const START_LIST_FILE: &str = "/run/nixos/start-list";
const RESTART_LIST_FILE: &str = "/run/nixos/restart-list";
const RELOAD_LIST_FILE: &str = "/run/nixos/reload-list";
const TRY_RESTART_LIST_FILE: &str = "/run/nixos/try-restart-list";

// Parse restart/reload requests by the activation script. Activation scripts may write
// newline-separated units to the restart file and switch-to-configuration will handle them. While
// `stopIfChanged = true` is ignored, switch-to-configuration will handle `restartIfChanged =
// false` and `reloadIfChanged = true`. This is the same as specifying a restart trigger in the
// NixOS module.
// In addition, switch-to-configuration will handle notSocketActivated=true to disable treatment
// of units as "socket-activated" even though they might have any associated sockets.
//
// The reload file asks this program to reload a unit. This is the same as specifying a reload
// trigger in the NixOS module and can be ignored if the unit is restarted in this activation.
const RESTART_BY_ACTIVATION_LIST_FILE: &str = "/run/nixos/activation-restart-list";
const RELOAD_BY_ACTIVATION_LIST_FILE: &str = "/run/nixos/activation-reload-list";
const DRY_RESTART_BY_ACTIVATION_LIST_FILE: &str = "/run/nixos/dry-activation-restart-list";
const DRY_RELOAD_BY_ACTIVATION_LIST_FILE: &str = "/run/nixos/dry-activation-reload-list";

// Reuse the same default timeout that systemd uses. See https://github.com/systemd/systemd/blob/8b4278d12ec55cc3f96764bc8197e1055fbb6d3f/src/libsystemd/sd-bus/bus-internal.h#L312
const BUS_TIMEOUT: Duration = Duration::from_secs(25);

// Reuse the same daemon reload/reexecute timeout that systemd uses. See https://github.com/systemd/systemd/blob/5366dbdbd44ba4dc0c914dd4daa1a5297e0b2bde/src/basic/constants.h#L18
const DAEMON_RELOAD_TIMEOUT: Duration = Duration::from_secs(180);

// Used during times of waiting for D-Bus to process messages.
const DBUS_PROCESS_TIME: Duration = Duration::from_millis(500);

// Matches a templated unit instance (e.g. `foo@bar.service`), capturing the
// template name and the unit-type suffix.
// FIXME: instance names may contain `.`; this regex predates this file and is
// kept as-is to avoid behaviour changes here. Revisit separately.
static TEMPLATE_UNIT_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"^(.*)@[^\.]*\.(.*)$").expect("systemd template-unit regex is valid")
});

// Matches a unit name, capturing everything up to the type suffix.
static UNIT_NAME_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"^(.*)\.[[:lower:]]*$").expect("systemd unit-name regex is valid")
});

#[derive(Debug, Clone, PartialEq)]
enum Action {
    Switch,
    Check,
    Boot,
    Test,
    DryActivate,
}

impl std::str::FromStr for Action {
    type Err = anyhow::Error;

    fn from_str(s: &str) -> std::result::Result<Self, Self::Err> {
        Ok(match s {
            "switch" => Self::Switch,
            "boot" => Self::Boot,
            "test" => Self::Test,
            "dry-activate" => Self::DryActivate,
            "check" => Self::Check,
            _ => bail!("invalid action {s}"),
        })
    }
}

impl From<&Action> for &'static str {
    fn from(val: &Action) -> Self {
        match val {
            Action::Switch => "switch",
            Action::Boot => "boot",
            Action::Test => "test",
            Action::DryActivate => "dry-activate",
            Action::Check => "check",
        }
    }
}

/// Scope of systemd unit management. System units live in /etc/systemd/system and
/// are managed via the system bus; user units live in /etc/systemd/user and are
/// managed via each logged-in user's session bus.
#[derive(Debug, Clone, Copy, PartialEq)]
enum UnitScope {
    System,
    User,
}

impl UnitScope {
    /// Path relative to a toplevel (or to /) where this scope's NixOS-managed
    /// unit files live.
    fn etc_dir(&self) -> &'static str {
        match self {
            UnitScope::System => "etc/systemd/system",
            UnitScope::User => "etc/systemd/user",
        }
    }

    /// Absolute path to the currently-active unit directory for this scope.
    fn current_dir(&self) -> &'static Path {
        Path::new(match self {
            UnitScope::System => "/etc/systemd/system",
            UnitScope::User => "/etc/systemd/user",
        })
    }

    /// Directory where unit action lists are persisted for
    /// resume-after-interrupt. The user scope uses XDG_RUNTIME_DIR so the
    /// unprivileged child can write to it.
    fn list_dir(&self) -> PathBuf {
        match self {
            UnitScope::System => PathBuf::from("/run/nixos"),
            UnitScope::User => {
                // The parent always sets XDG_RUNTIME_DIR when spawning the
                // user-scope child.
                let runtime_dir = std::env::var("XDG_RUNTIME_DIR")
                    .ok()
                    .filter(|d| !d.is_empty())
                    .expect("XDG_RUNTIME_DIR must be set and non-empty for the user scope");
                PathBuf::from(runtime_dir).join("nixos")
            }
        }
    }

    fn start_list_file(&self) -> PathBuf {
        self.list_dir().join("start-list")
    }
    fn restart_list_file(&self) -> PathBuf {
        self.list_dir().join("restart-list")
    }
    fn reload_list_file(&self) -> PathBuf {
        self.list_dir().join("reload-list")
    }
}

// Allow for this switch-to-configuration to remain consistent with the perl implementation.
// Perl's "die" uses errno to set the exit code: https://perldoc.perl.org/perlvar#%24%21
fn die() -> ! {
    let code = match std::io::Error::last_os_error().raw_os_error().unwrap_or(1) {
        // Ensure that even if errno did not point to a helpful error code, we still have a
        // non-zero exit code
        0 => 1,
        other => other,
    };

    std::process::exit(code);
}

/// Parses the key-value pairs of `/etc/os-release`.
/// Absence or emptiness of the file become the empty map.
/// Failure to read returns an error Result.
fn parse_os_release() -> Result<HashMap<String, String>> {
    let contents = match std::fs::read_to_string("/etc/os-release") {
        Ok(contents) => contents,
        Err(err) if err.kind() == std::io::ErrorKind::NotFound => String::new(),
        Err(err) => return Err(err).context("Failed to read /etc/os-release"),
    };
    Ok(contents.lines().fold(HashMap::new(), |mut acc, line| {
        if let Some((k, v)) = line.split_once('=') {
            acc.insert(k.to_string(), v.to_string());
        }

        acc
    }))
}

fn do_pre_switch_check(command: &str, toplevel: &Path, action: &Action) -> Result<()> {
    let mut cmd_split = command.split_whitespace();
    let Some(argv0) = cmd_split.next() else {
        bail!("missing first argument in pre-switch check");
    };

    match std::process::Command::new(argv0)
        .args(cmd_split.collect::<Vec<&str>>())
        .arg(toplevel)
        .arg::<&str>(action.into())
        .spawn()
        .map(|mut child| child.wait())
    {
        Ok(Ok(status)) if status.success() => {}
        _ => {
            eprintln!("Pre-switch checks failed");
            std::process::exit(1);
        }
    }

    Ok(())
}

fn do_install_bootloader(command: &str, toplevel: &Path) -> Result<()> {
    let mut cmd_split = command.split_whitespace();
    let Some(argv0) = cmd_split.next() else {
        bail!("missing first argument in install bootloader commands");
    };

    match std::process::Command::new(argv0)
        .args(cmd_split.collect::<Vec<&str>>())
        .arg(toplevel)
        .spawn()
        .map(|mut child| child.wait())
    {
        Ok(Ok(status)) if status.success() => {}
        _ => {
            eprintln!("Failed to install bootloader");
            std::process::exit(1);
        }
    }

    Ok(())
}

extern "C" fn handle_sigpipe(_signal: nix::libc::c_int) {}

fn required_env(var: &str) -> anyhow::Result<String> {
    std::env::var(var).with_context(|| format!("missing required environment variable ${var}"))
}

struct UnitState<'a, 'b> {
    state: String,
    substate: String,
    proxy: Proxy<'a, &'b LocalConnection>,
}

// Asks the currently running systemd instance via dbus which units are active. Returns a hash
// where the key is the name of each unit and the value a hash of load, state, substate.
fn get_active_units<'a, 'b>(
    systemd_manager: &Proxy<'a, &'b LocalConnection>,
) -> Result<HashMap<String, UnitState<'a, 'b>>> {
    let units = systemd_manager
        .list_units_by_patterns(Vec::new(), Vec::new())
        .context("Failed to list systemd units")?;

    Ok(units
        .into_iter()
        .filter_map(
            |(
                id,
                _description,
                _load_state,
                state,
                substate,
                following,
                unit_path,
                _job_id,
                _job_type,
                _job_path,
            )| {
                let proxy = systemd_manager.connection.with_proxy(
                    "org.freedesktop.systemd1",
                    unit_path,
                    Duration::from_millis(5000),
                );

                if following.is_empty() && state != "inactive" {
                    Some((
                        id,
                        UnitState {
                            state,
                            substate,
                            proxy,
                        },
                    ))
                } else {
                    None
                }
            },
        )
        .fold(HashMap::new(), |mut acc, (id, unit_state)| {
            acc.insert(id, unit_state);

            acc
        }))
}

/// Returns the active services whose mount namespace still resolves /etc through a stale
/// superblock, plus warnings for units that could not be inspected.
///
/// Replacing the /etc mount during activation (`system.etc.overlay.enable`) only happens in the
/// host mount namespace. Other namespaces receive the new mount via mount event propagation,
/// moved beneath their /etc copy, and the kernel then reveals it by unmounting the copy.
/// That unmount is skipped for copies with namespace-local child mounts (created by e.g.
/// BindReadOnlyPaths= or ConfigurationDirectory= sandboxing), leaving the service on the previous
/// generation's /etc until restarted, with the current /etc invisible beneath it.
fn stale_etc_units(
    active_units: &HashMap<String, UnitState>,
) -> Result<(Vec<String>, Vec<anyhow::Error>)> {
    let mut stale = Vec::new();
    let mut warnings = Vec::new();

    let host_etc = std::fs::metadata("/etc").context("Failed to stat /etc")?;

    for (name, unit) in active_units {
        if !name.ends_with(".service") {
            continue;
        }
        match unit_uses_stale_etc(unit, host_etc.dev()) {
            Ok(true) => stale.push(name.clone()),
            Ok(false) => {}
            Err(err) => {
                warnings.push(err.context(format!("Failed to inspect {name}")));
            }
        }
    }

    Ok((stale, warnings))
}

/// Whether the unit's main process resolves /etc through a stale superblock, true if the current
/// host /etc mount was propagated into the unit's mount namespace but is stuck beneath the mount
/// the unit still resolves.
fn unit_uses_stale_etc(unit: &UnitState, host_etc_dev: u64) -> Result<bool> {
    let pid: u32 = unit
        .proxy
        .get("org.freedesktop.systemd1.Service", "MainPID")
        .context("Failed to get MainPID")?;
    // No main process to inspect, e.g. RemainAfterExit= oneshots.
    if pid == 0 {
        return Ok(false);
    }

    // The path resolves through the unit's mount namespace. The device identifies the
    // superblock.
    let Some(etc) = stat_process_path(&format!("/proc/{pid}/root/etc"))? else {
        // The process exited mid-scan.
        return Ok(false);
    };
    if etc.dev() == host_etc_dev {
        // Same superblock, so the umount of the old mount propagated already
        return Ok(false);
    }

    // Different superblock, check whether the new mount sits beneath, or whether
    // we are in a mount namespace that opted out of mount propagation.
    current_etc_tucked_beneath(pid, etc.dev(), host_etc_dev)
}

/// Whether, in the mount namespace of the given process, the /etc mount with device `host_dev`
/// sits directly beneath the /etc mount with device `top_dev`. Mounting beneath a mount makes the
/// new mount its parent.
fn current_etc_tucked_beneath(pid: u32, top_dev: u64, host_dev: u64) -> Result<bool> {
    let pid = i32::try_from(pid).context("Invalid pid")?;
    let Ok(process) = procfs::process::Process::new(pid) else {
        // The process exited mid-scan.
        return Ok(false);
    };
    let mountinfo = match process.mountinfo() {
        Ok(mountinfo) => mountinfo,
        Err(procfs::ProcError::NotFound(_)) => return Ok(false),
        Err(err) => {
            return Err(err).with_context(|| format!("Failed to read mountinfo of pid {pid}"));
        }
    };

    // Formats a device number the way mountinfo's `majmin` field spells it.
    let major_minor = |dev: u64| {
        format!(
            "{}:{}",
            nix::sys::stat::major(dev),
            nix::sys::stat::minor(dev)
        )
    };

    let etc_mounts: Vec<_> = mountinfo
        .into_iter()
        .filter(|mount| mount.mount_point == Path::new("/etc"))
        .collect();
    let Some(top_mount) = etc_mounts
        .iter()
        .find(|mount| mount.majmin == major_minor(top_dev))
    else {
        return Ok(false);
    };
    let top_mount_parent_id = top_mount.pid;
    // Look for a mount that is the *parent* of the top mount and has same device as the
    // host_dev.
    // When we slide a mount underneath the previous /etc mountpoint, it means that the
    // new mount is now the *parent* of the old one since it sits one layer lower in the
    // mount tree, beneath the old mount.
    Ok(etc_mounts
        .iter()
        .any(|mount| mount.mnt_id == top_mount_parent_id && mount.majmin == major_minor(host_dev)))
}

/// Paths of a unit's file in the given toplevel. Template instances without their own unit file
/// fall back to their template unit. Returns the unit file, the base unit name and the base unit
/// file.
fn toplevel_unit_paths(toplevel: &Path, unit: &str) -> (PathBuf, String, PathBuf) {
    let unit_file = toplevel.join("etc/systemd/system").join(unit);
    let mut base_unit = unit.to_string();
    let mut base_unit_file = unit_file.clone();

    // Detect template instances.
    if !unit_file.exists() {
        if let Some((Some(template_name), Some(template_instance))) =
            TEMPLATE_UNIT_RE.captures(unit).map(|captures| {
                (
                    captures.get(1).map(|c| c.as_str()),
                    captures.get(2).map(|c| c.as_str()),
                )
            })
        {
            base_unit = format!("{template_name}@.{template_instance}");
            base_unit_file = toplevel.join("etc/systemd/system").join(&base_unit);
        }
    }

    (unit_file, base_unit, base_unit_file)
}

/// Whether the unit opted out of being restarted for a stale /etc, either specifically
/// (X-RestartOnStaleEtc=false) or in general (X-RestartIfChanged=false).
fn opts_out_of_stale_etc_restart(toplevel: &Path, unit: &str) -> bool {
    let (unit_file, _, base_unit_file) = toplevel_unit_paths(toplevel, unit);
    let Ok(unit_info) = parse_unit(&unit_file, &base_unit_file) else {
        // Not a unit managed by this configuration, restart it.
        return false;
    };
    !parse_systemd_bool(Some(&unit_info), "Service", "X-RestartIfChanged", true)
        || !parse_systemd_bool(Some(&unit_info), "Service", "X-RestartOnStaleEtc", true)
}

/// stat() that treats a path vanishing (process exit during the scan) as absence instead of an
/// error.
fn stat_process_path(path: &str) -> Result<Option<std::fs::Metadata>> {
    match std::fs::metadata(path) {
        Ok(metadata) => Ok(Some(metadata)),
        Err(err) if err.kind() == std::io::ErrorKind::NotFound => Ok(None),
        Err(err) => Err(err).with_context(|| format!("Failed to stat {path}")),
    }
}

// This function takes a single ini file that specified systemd configuration like unit
// configuration and parses it into a HashMap where the keys are the sections of the unit file and
// the values are HashMaps themselves. These HashMaps have the unit file keys as their keys (left
// side of =) and an array of all values that were set as their values. If a value is empty (for
// example `ExecStart=`), then all current definitions are removed.
//
// Instead of returning the HashMap, this function takes a mutable reference to a HashMap to return
// the data in. This allows calling the function multiple times with the same Hashmap to parse
// override files.
fn parse_systemd_ini(data: &mut UnitInfo, mut unit_file: impl Read) -> Result<()> {
    let mut unit_file_content = String::new();
    _ = unit_file
        .read_to_string(&mut unit_file_content)
        .context("Failed to read unit file")?;

    let ini = Ini::load_from_str_opt(
        &unit_file_content,
        ParseOption {
            enabled_quote: true,
            enabled_indented_mutiline_value: false,
            enabled_preserve_key_leading_whitespace: false,
            // Allow for escaped characters that won't get interpreted by the INI parser. These
            // often show up in systemd unit files device/mount/swap unit names (e.g. dev-disk-by\x2dlabel-root.device).
            enabled_escape: false,
        },
    )
    .context("Failed parse unit file as INI")?;

    // Copy over all sections
    for (section, properties) in ini.iter() {
        let Some(section) = section else {
            continue;
        };

        if section == "Install" {
            // Skip the [Install] section because it has no relevant keys for us
            continue;
        }

        let section_map = if let Some(section_map) = data.get_mut(section) {
            section_map
        } else {
            data.insert(section.to_string(), HashMap::new());
            data.get_mut(section)
                .ok_or(anyhow!("section name should exist in hashmap"))?
        };

        for (ini_key, _) in properties {
            let values = properties.get_all(ini_key);
            let values = values
                .into_iter()
                .map(String::from)
                .collect::<Vec<String>>();

            // Go over all values
            let mut new_vals = Vec::new();
            let mut clear_existing = false;

            for val in values {
                // If a value is empty, it's an override that tells us to clean the value
                if val.is_empty() {
                    new_vals.clear();
                    clear_existing = true;
                } else {
                    new_vals.push(val);
                }
            }

            match (section_map.get_mut(ini_key), clear_existing) {
                (Some(existing_vals), false) => existing_vals.extend(new_vals),
                _ => _ = section_map.insert(ini_key.to_string(), new_vals),
            };
        }
    }

    Ok(())
}

/// Glob for `<unit_path>.d/*.conf`, escaping any glob metacharacters in the
/// path prefix so unit names containing e.g. `\` (from systemd-escape) are
/// matched literally.
fn unit_dropin_glob(unit_path: &Path) -> Result<glob::Paths> {
    let prefix = glob::Pattern::escape(&format!("{}.d", unit_path.display()));
    glob(&format!("{prefix}/*.conf")).context("Invalid glob pattern")
}

// This function takes the path to a systemd configuration file (like a unit configuration) and
// parses it into a UnitInfo structure.
//
// If a directory with the same basename ending in .d exists next to the unit file, it will be
// assumed to contain override files which will be parsed as well and handled properly.
fn parse_unit(unit_file: &Path, base_unit_path: &Path) -> Result<UnitInfo> {
    // Parse the main unit and all overrides
    let mut unit_data = HashMap::new();

    let base_unit_file = std::fs::File::open(base_unit_path)
        .with_context(|| format!("Failed to open unit file {}", base_unit_path.display()))?;
    parse_systemd_ini(&mut unit_data, base_unit_file).with_context(|| {
        format!(
            "Failed to parse systemd unit file {}",
            base_unit_path.display()
        )
    })?;

    for entry in unit_dropin_glob(base_unit_path)? {
        let Ok(entry) = entry else {
            continue;
        };

        let unit_file = std::fs::File::open(&entry)
            .with_context(|| format!("Failed to open unit file {}", entry.display()))?;
        parse_systemd_ini(&mut unit_data, unit_file)?;
    }

    // Handle drop-in template-unit instance overrides
    if unit_file != base_unit_path {
        for entry in unit_dropin_glob(unit_file)? {
            let Ok(entry) = entry else {
                continue;
            };

            let unit_file = std::fs::File::open(&entry)
                .with_context(|| format!("Failed to open unit file {}", entry.display()))?;
            parse_systemd_ini(&mut unit_data, unit_file)?;
        }
    }

    Ok(unit_data)
}

// Checks whether a specified boolean in a systemd unit is true or false, with a default that is
// applied when the value is not set.
fn parse_systemd_bool(
    unit_data: Option<&UnitInfo>,
    section_name: &str,
    bool_name: &str,
    default: bool,
) -> bool {
    if let Some(Some(Some(Some(b)))) = unit_data.map(|data| {
        data.get(section_name).map(|section| {
            section.get(bool_name).map(|vals| {
                vals.last()
                    .map(|last| matches!(last.as_str(), "1" | "yes" | "true" | "on"))
            })
        })
    }) {
        b
    } else {
        default
    }
}

#[derive(Debug, PartialEq)]
enum UnitComparison {
    Equal,
    UnequalNeedsRestart,
    UnequalNeedsReload,
}

// Compare the contents of two unit files and return whether the unit needs to be restarted or
// reloaded. If the units differ, the service is restarted unless the only difference is
// `X-Reload-Triggers` in the `[Unit]` section, `Options` in the `[Mount]` section, or `ExecReload`
// in the `[Service]` section, in which case the unit is reloaded rather than restarted. Removing
// `ExecReload` is treated as a no-op since the running process is unaffected and the new unit can
// no longer be reloaded.
fn compare_units(current_unit: &UnitInfo, new_unit: &UnitInfo) -> UnitComparison {
    let mut ret = UnitComparison::Equal;

    let unit_section_ignores = HashMap::from(
        [
            "X-Reload-Triggers",
            "Description",
            "Documentation",
            "OnFailure",
            "OnSuccess",
            "OnFailureJobMode",
            "IgnoreOnIsolate",
            "StopWhenUnneeded",
            "RefuseManualStart",
            "RefuseManualStop",
            "AllowIsolate",
            "CollectMode",
            "SourcePath",
        ]
        .map(|name| (name, ())),
    );

    let mut section_cmp = new_unit.keys().fold(HashMap::new(), |mut acc, key| {
        acc.insert(key.as_str(), ());
        acc
    });

    // Iterate over the sections
    for (section_name, section_val) in current_unit {
        // Missing section in the new unit?
        if !section_cmp.contains_key(section_name.as_str()) {
            // If the [Unit] section was removed, make sure that only keys were in it that are
            // ignored
            if section_name == "Unit" {
                for ini_key in section_val.keys() {
                    if !unit_section_ignores.contains_key(ini_key.as_str()) {
                        return UnitComparison::UnequalNeedsRestart;
                    }
                }
                continue; // check the next section
            } else if section_name == "Service"
                && section_val.len() == 1
                && section_val.contains_key("ExecReload")
            {
                // Dropping ExecReload does not affect the running process and the
                // new unit can no longer be reloaded, so there is nothing to do.
                continue;
            } else {
                return UnitComparison::UnequalNeedsRestart;
            }
        }

        section_cmp.remove(section_name.as_str());

        // Comparison hash for the section contents
        let mut ini_cmp = new_unit
            .get(section_name)
            .map(|section_val| {
                section_val.keys().fold(HashMap::new(), |mut acc, ini_key| {
                    acc.insert(ini_key.as_str(), ());
                    acc
                })
            })
            .unwrap_or_default();

        // Iterate over the keys of the section
        for (ini_key, current_value) in section_val {
            ini_cmp.remove(ini_key.as_str());
            let Some(Some(new_value)) = new_unit
                .get(section_name)
                .map(|section| section.get(ini_key))
            else {
                // If the key is missing in the new unit, they are different unless the key that is
                // now missing is one of the ignored keys
                if section_name == "Unit" && unit_section_ignores.contains_key(ini_key.as_str()) {
                    continue;
                }
                // Dropping ExecReload does not affect the running process and the
                // new unit can no longer be reloaded, so there is nothing to do.
                if section_name == "Service" && ini_key == "ExecReload" {
                    continue;
                }
                return UnitComparison::UnequalNeedsRestart;
            };

            // If the contents are different, the units are different
            if current_value != new_value {
                if section_name == "Unit" {
                    if ini_key == "X-Reload-Triggers" {
                        ret = UnitComparison::UnequalNeedsReload;
                        continue;
                    } else if unit_section_ignores.contains_key(ini_key.as_str()) {
                        continue;
                    }
                }

                // If this is a service unit, check if it was only `ExecReload`
                if section_name == "Service" && ini_key == "ExecReload" {
                    ret = UnitComparison::UnequalNeedsReload;
                    continue;
                }

                // If this is a mount unit, check if it was only `Options`
                if section_name == "Mount" && ini_key == "Options" {
                    ret = UnitComparison::UnequalNeedsReload;
                    continue;
                }

                return UnitComparison::UnequalNeedsRestart;
            }
        }

        // A key was introduced that was missing in the previous unit
        if !ini_cmp.is_empty() {
            if section_name == "Unit" {
                for (ini_key, _) in ini_cmp {
                    if ini_key == "X-Reload-Triggers" {
                        ret = UnitComparison::UnequalNeedsReload;
                    } else if unit_section_ignores.contains_key(ini_key) {
                        continue;
                    } else {
                        return UnitComparison::UnequalNeedsRestart;
                    }
                }
            } else if section_name == "Service"
                && ini_cmp.len() == 1
                && ini_cmp.contains_key("ExecReload")
            {
                ret = UnitComparison::UnequalNeedsReload;
                continue;
            } else {
                return UnitComparison::UnequalNeedsRestart;
            }
        }
    }

    // A section was introduced that was missing in the previous unit
    if !section_cmp.is_empty() {
        if section_cmp.keys().len() == 1 {
            // Dispatch on which section is actually new.
            if section_cmp.contains_key("Unit") {
                if let Some(new_unit_unit) = new_unit.get("Unit") {
                    for ini_key in new_unit_unit.keys() {
                        if !unit_section_ignores.contains_key(ini_key.as_str()) {
                            return UnitComparison::UnequalNeedsRestart;
                        } else if ini_key == "X-Reload-Triggers" {
                            ret = UnitComparison::UnequalNeedsReload;
                        }
                    }
                }
            } else if section_cmp.contains_key("Service") {
                if let Some(new_unit_service) = new_unit.get("Service") {
                    if new_unit_service.len() == 1 && new_unit_service.contains_key("ExecReload") {
                        ret = UnitComparison::UnequalNeedsReload;
                    } else {
                        return UnitComparison::UnequalNeedsRestart;
                    }
                }
            } else {
                return UnitComparison::UnequalNeedsRestart;
            }
        } else {
            return UnitComparison::UnequalNeedsRestart;
        }
    }

    ret
}

// Called when a unit exists in both the old systemd and the new system and the units differ. This
// figures out of what units are to be stopped, restarted, reloaded, started, and skipped.
fn handle_modified_unit(
    toplevel: &Path,
    scope: UnitScope,
    unit: &str,
    base_name: &str,
    new_unit_file: &Path,
    new_base_unit_file: &Path,
    new_unit_info: Option<&UnitInfo>,
    active_cur: &HashMap<String, UnitState>,
    units_to_stop: &mut HashMap<String, ()>,
    units_to_start: &mut HashMap<String, ()>,
    units_to_reload: &mut HashMap<String, ()>,
    units_to_restart: &mut HashMap<String, ()>,
    units_to_skip: &mut HashMap<String, ()>,
) -> Result<()> {
    let start_list = scope.start_list_file();
    let restart_list = scope.restart_list_file();
    let reload_list = scope.reload_list_file();
    let use_restart_as_stop_and_start = new_unit_info.is_none();

    if cannot_be_restarted_directly(unit) {
        // Do nothing.  These cannot be restarted directly.

        // Slices and Paths don't have to be restarted since properties (resource limits and
        // inotify watches) seem to get applied on daemon-reload.
    } else if unit.ends_with(".mount") {
        // Just restart the unit. We wouldn't have gotten into this subroutine if only `Options`
        // was changed, in which case the unit would be reloaded. The only exception is / and /nix
        // because it's very unlikely we can safely unmount them so we reload them instead. This
        // means that we may not get all changes into the running system but it's better than
        // crashing it.
        if unit == "-.mount" || unit == "nix.mount" {
            units_to_reload.insert(unit.to_string(), ());
            record_unit(&reload_list, unit);
        } else {
            units_to_restart.insert(unit.to_string(), ());
            record_unit(&restart_list, unit);
        }
    } else if unit.ends_with(".socket") {
        // FIXME: do something?
        // Attempt to fix this: https://github.com/NixOS/nixpkgs/pull/141192
        // Revert of the attempt: https://github.com/NixOS/nixpkgs/pull/147609
        // More details: https://github.com/NixOS/nixpkgs/issues/74899#issuecomment-981142430
    } else {
        let fallback = parse_unit(new_unit_file, new_base_unit_file)?;
        let new_unit_info = if new_unit_info.is_some() {
            new_unit_info
        } else {
            Some(&fallback)
        };

        if parse_systemd_bool(new_unit_info, "Service", "X-ReloadIfChanged", false)
            && !units_to_restart.contains_key(unit)
            && !(if use_restart_as_stop_and_start {
                units_to_restart.contains_key(unit)
            } else {
                units_to_stop.contains_key(unit)
            })
        {
            units_to_reload.insert(unit.to_string(), ());
            record_unit(&reload_list, unit);
        } else if !parse_systemd_bool(new_unit_info, "Service", "X-RestartIfChanged", true)
            || parse_systemd_bool(new_unit_info, "Unit", "RefuseManualStop", false)
            || parse_systemd_bool(new_unit_info, "Unit", "X-OnlyManualStart", false)
        {
            units_to_skip.insert(unit.to_string(), ());
        } else {
            // It doesn't make sense to stop and start non-services because they can't have
            // ExecStop=
            if !parse_systemd_bool(new_unit_info, "Service", "X-StopIfChanged", true)
                || !unit.ends_with(".service")
            {
                // This unit should be restarted instead of stopped and started.
                units_to_restart.insert(unit.to_string(), ());
                record_unit(&restart_list, unit);
            } else {
                // If this unit is socket-activated, then stop the socket unit(s) as well, and
                // restart the socket(s) instead of the service.
                // We count as "socket-activated" any unit that doesn't declare itself not so
                // via X-NotSocketActivated, that has any associated .socket units.
                let mut socket_activated = false;
                if unit.ends_with(".service") {
                    let mut sockets = if let Some(Some(Some(sockets))) = new_unit_info.map(|info| {
                        info.get("Service")
                            .map(|service_section| service_section.get("Sockets"))
                    }) {
                        sockets
                            .join(" ")
                            .split_whitespace()
                            .map(String::from)
                            .collect()
                    } else {
                        Vec::new()
                    };

                    if sockets.is_empty() {
                        // For a templated instance (`foo@bar.service`), `base_name`
                        // includes the trailing `@`; the implicitly-associated socket
                        // is `foo.socket`, so strip it.
                        let socket_base = base_name.strip_suffix('@').unwrap_or(base_name);
                        sockets.push(format!("{socket_base}.socket"));
                    }

                    for socket in &sockets {
                        let socket_in_new_config =
                            toplevel.join(scope.etc_dir()).join(socket).exists();

                        if active_cur.contains_key(socket) {
                            // We can now be sure this is a socket-activated unit

                            if use_restart_as_stop_and_start {
                                units_to_restart.insert(socket.to_string(), ());
                            } else {
                                units_to_stop.insert(socket.to_string(), ());
                            }

                            // Only restart sockets that actually exist in new configuration:
                            if socket_in_new_config {
                                if use_restart_as_stop_and_start {
                                    units_to_restart.insert(socket.to_string(), ());
                                    record_unit(&restart_list, socket);
                                } else {
                                    units_to_start.insert(socket.to_string(), ());
                                    record_unit(&start_list, socket);
                                }

                                socket_activated = true;
                            }
                        } else if socket_in_new_config {
                            // Transitioning to socket activation; let the socket start it.
                            socket_activated = true;
                        }
                    }
                }
                if parse_systemd_bool(new_unit_info, "Service", "X-NotSocketActivated", false) {
                    // If the unit explicitly opts out of socket
                    // activation, restart it as if it weren't (but do
                    // restart its sockets, that's fine):
                    socket_activated = false;
                }

                // If the unit is not socket-activated, record that this unit needs to be started
                // below. We write this to a file to ensure that the service gets restarted if
                // we're interrupted.
                if !socket_activated {
                    if use_restart_as_stop_and_start {
                        units_to_restart.insert(unit.to_string(), ());
                        record_unit(&restart_list, unit);
                    } else {
                        units_to_start.insert(unit.to_string(), ());
                        record_unit(&start_list, unit);
                    }
                }

                if use_restart_as_stop_and_start {
                    units_to_restart.insert(unit.to_string(), ());
                } else {
                    units_to_stop.insert(unit.to_string(), ());
                }
            }

            // Remove from units to reload so we don't restart and reload
            if units_to_reload.remove(unit).is_some() {
                unrecord_unit(&reload_list, unit);
            }
        }
    }

    Ok(())
}

// Writes a unit name into a given file to be more resilient against crashes of the script. Does
// nothing when the action is dry-activate.
fn record_unit(p: impl AsRef<Path>, unit: &str) {
    if ACTION.get() != Some(&Action::DryActivate) {
        if let Ok(mut f) = std::fs::File::options().append(true).create(true).open(p) {
            _ = writeln!(&mut f, "{unit}");
        }
    }
}

// The opposite of record_unit, removes a unit name from a file
fn unrecord_unit(p: impl AsRef<Path>, unit: &str) {
    if ACTION.get() != Some(&Action::DryActivate) {
        if let Ok(contents) = std::fs::read_to_string(&p) {
            if let Ok(mut f) = std::fs::File::options()
                .write(true)
                .truncate(true)
                .create(true)
                .open(&p)
            {
                contents
                    .lines()
                    .filter(|line| line != &unit)
                    .for_each(|line| _ = writeln!(&mut f, "{line}"))
            }
        }
    }
}

fn map_from_list_file(p: impl AsRef<Path>) -> HashMap<String, ()> {
    std::fs::read_to_string(p)
        .unwrap_or_default()
        .lines()
        .filter(|line| !line.is_empty())
        .fold(HashMap::new(), |mut acc, line| {
            acc.insert(line.to_string(), ());
            acc
        })
}

#[derive(Debug)]
struct Filesystem {
    device: String,
    fs_type: String,
    options: String,
}

#[derive(Debug)]
#[allow(unused)]
struct Swap(String);

// Parse a fstab file, given its path. Returns a tuple of filesystems and swaps.
//
// Filesystems is a hash of mountpoint and { device, fsType, options } Swaps is a hash of device
// and { options }
fn parse_fstab(fstab: impl BufRead) -> (HashMap<String, Filesystem>, HashMap<String, Swap>) {
    let mut filesystems = HashMap::new();
    let mut swaps = HashMap::new();

    for line in fstab.lines() {
        let Ok(line) = line else {
            break;
        };

        if line.contains('#') {
            continue;
        }

        let mut split = line.split_whitespace();
        let (Some(device), Some(mountpoint), Some(fs_type), options) = (
            split.next(),
            split.next(),
            split.next(),
            split.next().unwrap_or_default(),
        ) else {
            continue;
        };

        if fs_type == "swap" {
            swaps.insert(device.to_string(), Swap(options.to_string()));
        } else {
            filesystems.insert(
                mountpoint.to_string(),
                Filesystem {
                    device: device.to_string(),
                    fs_type: fs_type.to_string(),
                    options: options.to_string(),
                },
            );
        }
    }

    (filesystems, swaps)
}

/// Whether a unit cannot be (re)started directly. Special targets are pulled
/// in by their dependents; slices and paths get their properties applied on
/// daemon-reload.
fn cannot_be_restarted_directly(unit: &str) -> bool {
    matches!(
        unit,
        "sysinit.target" | "basic.target" | "multi-user.target" | "graphical.target"
    ) || unit.ends_with(".path")
        || unit.ends_with(".slice")
}

// Returns a HashMap containing the same contents as the passed in `units`, minus the units in
// `units_to_filter`.
fn filter_units(
    units_to_filter: &HashMap<String, ()>,
    units: &HashMap<String, ()>,
) -> HashMap<String, ()> {
    let mut res = HashMap::new();

    for unit in units.keys() {
        if !units_to_filter.contains_key(unit) {
            res.insert(unit.to_string(), ());
        }
    }

    res
}

/// Action to take on a unit that migrated to NixOS ownership during the
/// post-activation pass. Honours the same X-* directives as
/// `handle_modified_unit`.
#[derive(Debug, PartialEq)]
enum MigrationAction {
    Skip,
    Reload,
    Restart,
    Start,
}

impl MigrationAction {
    /// Action to take on a migrated unit that is still active.
    fn for_active_unit(unit: &str, new_unit_info: &UnitInfo) -> Self {
        if cannot_be_restarted_directly(unit) {
            return Self::Skip;
        }

        if parse_systemd_bool(Some(new_unit_info), "Service", "X-ReloadIfChanged", false) {
            return Self::Reload;
        }

        if !parse_systemd_bool(Some(new_unit_info), "Service", "X-RestartIfChanged", true)
            || parse_systemd_bool(Some(new_unit_info), "Unit", "RefuseManualStop", false)
            || parse_systemd_bool(Some(new_unit_info), "Unit", "X-OnlyManualStart", false)
        {
            return Self::Skip;
        }

        Self::Restart
    }

    /// Action to take on a migrated unit that the previous owner stopped.
    fn for_stopped_unit(new_unit_info: &UnitInfo) -> Self {
        if parse_systemd_bool(Some(new_unit_info), "Unit", "RefuseManualStart", false)
            || parse_systemd_bool(Some(new_unit_info), "Unit", "X-OnlyManualStart", false)
        {
            return Self::Skip;
        }

        Self::Start
    }
}

fn unit_is_active(conn: &LocalConnection, unit: &str) -> Result<bool> {
    let unit_object_path = conn
        .with_proxy(
            "org.freedesktop.systemd1",
            "/org/freedesktop/systemd1",
            Duration::from_millis(5000),
        )
        .get_unit(unit)
        .with_context(|| format!("Failed to get unit {unit}"))?;

    let active_state: String = conn
        .with_proxy(
            "org.freedesktop.systemd1",
            unit_object_path,
            Duration::from_millis(5000),
        )
        .get("org.freedesktop.systemd1.Unit", "ActiveState")
        .with_context(|| format!("Failed to get ExecMainStatus for {unit}"))?;

    Ok(matches!(active_state.as_str(), "active" | "activating"))
}

static ACTION: OnceLock<Action> = OnceLock::new();

#[derive(Debug)]
enum Job {
    Start,
    Restart,
    Reload,
    Stop,
}

impl std::fmt::Display for Job {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "{}",
            match self {
                Job::Start => "start",
                Job::Restart => "restart",
                Job::Reload => "reload",
                Job::Stop => "stop",
            }
        )
    }
}

fn systemd1_proxy(conn: &LocalConnection) -> Proxy<'_, &LocalConnection> {
    conn.with_proxy(
        "org.freedesktop.systemd1",
        "/org/freedesktop/systemd1",
        BUS_TIMEOUT,
    )
}

fn login1_proxy(conn: &LocalConnection) -> Proxy<'_, &LocalConnection> {
    conn.with_proxy(
        "org.freedesktop.login1",
        "/org/freedesktop/login1",
        BUS_TIMEOUT,
    )
}

fn block_on_jobs(
    conn: &LocalConnection,
    submitted_jobs: &Rc<RefCell<HashMap<dbus::Path<'static>, Job>>>,
) -> anyhow::Result<()> {
    while !submitted_jobs.borrow().is_empty() {
        log::debug!(
            "waiting for submitted jobs to finish, still have {} job(s)",
            submitted_jobs.borrow().len()
        );
        _ = conn
            .process(DBUS_PROCESS_TIME)
            .context("Failed to process dbus messages while waiting for jobs")?;
    }
    Ok(())
}

fn remove_file_if_exists(p: impl AsRef<Path>) -> std::io::Result<()> {
    match std::fs::remove_file(p) {
        Err(err) if err.kind() != std::io::ErrorKind::NotFound => Err(err),
        _ => Ok(()),
    }
}

#[derive(Debug, PartialEq)]
enum UnitFileState {
    /// The file exists and resolves to a real unit file.
    Present,
    /// The file is a (chain of) symlink(s) to /dev/null, i.e. masked.
    Masked,
    /// The file does not exist, or is a dangling symlink.
    Missing,
}

impl UnitFileState {
    /// Whether the unit file is absent from the configuration, either because
    /// it does not exist or because it has been masked to /dev/null.
    fn is_gone(&self) -> bool {
        matches!(self, UnitFileState::Masked | UnitFileState::Missing)
    }
}

/// Classify a unit-file path. Unexpected I/O errors are propagated.
fn unit_file_state(unit_file: impl AsRef<Path>) -> Result<UnitFileState> {
    let path = unit_file.as_ref();
    match path.canonicalize() {
        Ok(target) if target == Path::new("/dev/null") => Ok(UnitFileState::Masked),
        Ok(_) => Ok(UnitFileState::Present),
        Err(err) if err.kind() == std::io::ErrorKind::NotFound => Ok(UnitFileState::Missing),
        Err(err) => {
            Err(err).with_context(|| format!("Failed to canonicalize unit file {}", path.display()))
        }
    }
}

/// Where `path` on the running system would point if `toplevel` were active.
fn path_in_toplevel(toplevel: &Path, path: &Path) -> PathBuf {
    if let Ok(rest) = path.strip_prefix("/run/current-system") {
        toplevel.join(rest)
    } else if let Ok(rest) = path.strip_prefix("/etc") {
        toplevel.join("etc").join(rest)
    } else {
        path.to_path_buf()
    }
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
fn loaded_from(fragment_path: &str, scope: UnitScope, toplevel: &Path) -> bool {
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
fn collect_unit_changes(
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

/// Performs switch-to-configuration functionality for a single non-root user
fn do_user_switch(parent_exe: String) -> anyhow::Result<()> {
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

fn usage(argv0: &str) -> ! {
    eprintln!(
        r#"Usage: {argv0} [check|switch|boot|test|dry-activate]
check:        run pre-switch checks and exit
switch:       make the configuration the boot default and activate now
boot:         make the configuration the boot default
test:         activate the configuration, but don't make it the boot default
dry-activate: show what would be done if this configuration were activated
"#
    );
    std::process::exit(1);
}

/// Performs switch-to-configuration functionality for the entire system
fn do_system_switch(action: Action) -> anyhow::Result<()> {
    log::debug!("Performing system switch");

    let out = PathBuf::from(required_env("OUT")?);
    let toplevel = PathBuf::from(required_env("TOPLEVEL")?);
    // Capture the old toplevel before the activation script updates
    // /run/current-system. We pass this to the per-user switch child so it can
    // compare old vs new user unit files after /etc has already been switched.
    let old_toplevel = Path::new("/run/current-system")
        .canonicalize()
        .unwrap_or_else(|_| PathBuf::from("/run/current-system"));
    let distro_id = required_env("DISTRO_ID")?;
    let pre_switch_check = required_env("PRE_SWITCH_CHECK")?;
    let install_bootloader = required_env("INSTALL_BOOTLOADER")?;
    let new_systemd = PathBuf::from(required_env("SYSTEMD")?);
    let log_level = if std::env::var("STC_DEBUG").is_ok() {
        LevelFilter::Debug
    } else {
        LevelFilter::Info
    };

    let action = ACTION.get_or_init(|| action);
    log::debug!("Using action {:?}", action);

    // The action that is to be performed (like switch, boot, test, dry-activate) Also exposed via
    // environment variable from now on
    std::env::set_var("NIXOS_ACTION", Into::<&'static str>::into(action));

    let os_release = parse_os_release().context("Failed to parse os-release")?;

    let distro_id_re = Regex::new(format!("^\"?{distro_id}\"?$").as_str())
        .context("Invalid regex for distro ID")?;

    // This is a NixOS installation if it has /etc/NIXOS or a proper /etc/os-release.
    if !Path::new("/etc/NIXOS").is_file()
        && !os_release
            .get("ID")
            .map(|id| distro_id_re.is_match(id))
            .unwrap_or_default()
    {
        eprintln!("This is not a NixOS installation!");
        die();
    }

    std::fs::create_dir_all("/run/nixos").context("Failed to create /run/nixos directory")?;
    let perms = std::fs::Permissions::from_mode(0o755);
    std::fs::set_permissions("/run/nixos", perms)
        .context("Failed to set permissions on /run/nixos directory")?;

    log::debug!("Creating lock file /run/nixos/switch-to-configuration.lock");
    let Ok(lock) = std::fs::OpenOptions::new()
        .append(true)
        .create(true)
        .open("/run/nixos/switch-to-configuration.lock")
    else {
        eprintln!("Could not open lock");
        die();
    };

    log::debug!("Acquiring lock on file /run/nixos/switch-to-configuration.lock");
    let Ok(_lock) = Flock::lock(lock, FlockArg::LockExclusiveNonblock) else {
        eprintln!("Could not acquire lock");
        die();
    };

    if syslog::init(Facility::LOG_USER, log_level, Some("nixos")).is_err() {
        bail!("Failed to initialize logger");
    }

    if std::env::var("NIXOS_NO_CHECK")
        .as_deref()
        .unwrap_or_default()
        != "1"
    {
        do_pre_switch_check(&pre_switch_check, &toplevel, action)?;
        log::debug!("Done performing pre-switch checks");
    }

    if *action == Action::Check {
        return Ok(());
    }

    // Install or update the bootloader.
    if matches!(action, Action::Switch | Action::Boot) {
        do_install_bootloader(&install_bootloader, &toplevel)?;
        log::debug!("Done performing bootloader installation");
    }

    // Just in case the new configuration hangs the system, do a sync now.
    if std::env::var("NIXOS_NO_SYNC")
        .as_deref()
        .unwrap_or_default()
        != "1"
    {
        let fd = nix::fcntl::open("/nix/store", OFlag::O_NOCTTY, Mode::S_IROTH)
            .context("Failed to open /nix/store")?;
        nix::unistd::syncfs(fd).context("Failed to sync /nix/store")?;
    }

    if *action == Action::Boot {
        std::process::exit(0);
    }

    let current_init_interface_version =
        std::fs::read_to_string("/run/current-system/init-interface-version").unwrap_or_default();

    let new_init_interface_version =
        std::fs::read_to_string(toplevel.join("init-interface-version"))
            .context("File init-interface-version should exist")?;

    // Check if we can activate the new configuration.
    if current_init_interface_version != new_init_interface_version {
        eprintln!(
            r#"Warning: the new NixOS configuration has an ‘init’ that is
incompatible with the current configuration.  The new configuration
won't take effect until you reboot the system.
"#
        );
        std::process::exit(100);
    }

    // Ignore SIGHUP so that we're not killed if we're running on (say) virtual console 1 and we
    // restart the "tty1" unit.
    let handler = SigHandler::Handler(handle_sigpipe);
    unsafe { signal::signal(Signal::SIGPIPE, handler) }.context("Failed to set SIGPIPE handler")?;

    let mut units_to_stop = HashMap::new();
    let mut units_to_skip = HashMap::new();
    let mut units_to_filter = HashMap::new(); // units not shown

    let mut units_to_start = map_from_list_file(START_LIST_FILE);
    let mut units_to_restart = map_from_list_file(RESTART_LIST_FILE);
    let mut units_to_reload = map_from_list_file(RELOAD_LIST_FILE);
    let mut units_to_try_restart = map_from_list_file(TRY_RESTART_LIST_FILE);

    let dbus_conn = LocalConnection::new_system().context("Failed to open dbus connection")?;
    let systemd = systemd1_proxy(&dbus_conn);
    let logind = login1_proxy(&dbus_conn);

    let submitted_jobs = Rc::new(RefCell::new(HashMap::new()));
    let finished_jobs = Rc::new(RefCell::new(HashMap::new()));

    let systemd_is_reloading = Rc::new(RefCell::new(false));

    systemd
        .subscribe()
        .context("Failed to subscribe to systemd dbus messages")?;

    let _systemd_is_reloading = systemd_is_reloading.clone();
    let reloading_token = systemd
        .match_signal(
            move |signal: OrgFreedesktopSystemd1ManagerReloading,
                  _: &LocalConnection,
                  _msg: &Message| {
                *_systemd_is_reloading.borrow_mut() = signal.active;

                true
            },
        )
        .context("Failed to add systemd Reloading match")?;

    let _submitted_jobs = submitted_jobs.clone();
    let _finished_jobs = finished_jobs.clone();
    let job_removed_token = systemd
        .match_signal(
            move |signal: OrgFreedesktopSystemd1ManagerJobRemoved,
                  _: &LocalConnection,
                  _msg: &Message| {
                if let Some(old) = _submitted_jobs.borrow_mut().remove(&signal.job) {
                    let mut finished_jobs = _finished_jobs.borrow_mut();
                    finished_jobs.insert(signal.job, (signal.unit, old, signal.result));
                }

                true
            },
        )
        .context("Failed to add systemd JobRemoved match")?;

    let current_active_units = get_active_units(&systemd)?;

    collect_unit_changes(
        &toplevel,
        UnitScope::System,
        &old_toplevel,
        &toplevel.join(UnitScope::System.etc_dir()),
        &current_active_units,
        &mut units_to_stop,
        &mut units_to_start,
        &mut units_to_reload,
        &mut units_to_restart,
        &mut units_to_skip,
        &mut units_to_filter,
    )?;

    // Compare the previous and new fstab to figure out which filesystems need a remount or need to
    // be unmounted. New filesystems are mounted automatically by starting local-fs.target.
    //
    // TODO: We should probably not reimplement some of the logic of systemd-fstab-generator, and
    // instead only consume and act upon the mount/automount units created from that generator.
    let (current_filesystems, current_swaps) = std::fs::read_to_string("/etc/fstab")
        .map(|fstab| parse_fstab(std::io::Cursor::new(fstab)))
        .unwrap_or_default();
    let (new_filesystems, new_swaps) = std::fs::read_to_string(toplevel.join("etc/fstab"))
        .map(|fstab| parse_fstab(std::io::Cursor::new(fstab)))
        .unwrap_or_default();

    for (mountpoint, current_filesystem) in current_filesystems {
        let current_is_automount = current_filesystem.options.contains("x-systemd.automount");
        let mount_unit = format!("{}.mount", libsystemd::unit::escape_path(&mountpoint));
        let automount_unit = format!("{}.automount", libsystemd::unit::escape_path(&mountpoint));

        if let Some(new_filesystem) = new_filesystems.get(&mountpoint) {
            if current_filesystem.fs_type != new_filesystem.fs_type
                || current_filesystem.device != new_filesystem.device
            {
                if matches!(mountpoint.as_str(), "/" | "/nix") {
                    if current_filesystem.options != new_filesystem.options {
                        // Mount options changes, so remount it.
                        units_to_reload.insert(mount_unit.to_string(), ());
                        record_unit(RELOAD_LIST_FILE, &mount_unit)
                    } else {
                        // Don't unmount / or /nix if the device changed
                        units_to_skip.insert(mount_unit, ());
                    }
                } else {
                    // Filesystem type or device changed, so unmount and mount it.
                    units_to_restart.insert(mount_unit.to_string(), ());
                    record_unit(RESTART_LIST_FILE, &mount_unit);
                }
            } else if current_filesystem.options != new_filesystem.options {
                // Mount options changes, so remount it.
                units_to_reload.insert(mount_unit.clone(), ());
                record_unit(RELOAD_LIST_FILE, &mount_unit)
            }
        } else {
            // Filesystem entry disappeared, so unmount it. Stopping the automount unit also stops
            // the mount unit.
            if current_is_automount {
                units_to_stop.insert(automount_unit, ());
            } else {
                units_to_stop.insert(mount_unit, ());
            }
        }
    }

    // Also handles swap devices.
    for (device, _) in current_swaps {
        if !new_swaps.contains_key(&device) {
            // Swap entry disappeared, so turn it off.  Can't use "systemctl stop" here because
            // systemd has lots of alias units that prevent a stop from actually calling "swapoff".
            if *action == Action::DryActivate {
                eprintln!("would stop swap device: {}", device);
            } else {
                eprintln!("stopping swap device: {}", device);
                let c_device = std::ffi::CString::new(device.clone())
                    .context("failed to convert device to cstring")?;
                if unsafe { nix::libc::swapoff(c_device.as_ptr()) } != 0 {
                    let err = std::io::Error::last_os_error();
                    eprintln!("Failed to stop swapping to {device}: {err}");
                }
            }
        }
        // FIXME: update swap options (i.e. its priority).
    }

    // Should we have systemd re-exec itself?
    let current_pid1_path = Path::new("/proc/1/exe")
        .canonicalize()
        .unwrap_or_else(|_| PathBuf::from("/unknown"));
    let current_systemd_system_config = Path::new("/etc/systemd/system.conf")
        .canonicalize()
        .unwrap_or_else(|_| PathBuf::from("/unknown"));
    let Ok(new_pid1_path) = new_systemd.join("lib/systemd/systemd").canonicalize() else {
        die();
    };
    let new_systemd_system_config = toplevel
        .join("etc/systemd/system.conf")
        .canonicalize()
        .unwrap_or_else(|_| PathBuf::from("/unknown"));

    let restart_systemd = current_pid1_path != new_pid1_path
        || current_systemd_system_config != new_systemd_system_config;

    let units_to_stop_filtered = filter_units(&units_to_filter, &units_to_stop);

    // Show dry-run actions.
    if *action == Action::DryActivate {
        if !units_to_stop_filtered.is_empty() {
            let mut units = units_to_stop_filtered
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!("would stop the following units: {}", units.join(", "));
        }

        if !units_to_skip.is_empty() {
            let mut units = units_to_skip
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!(
                "would NOT stop the following changed units: {}",
                units.join(", ")
            );
        }

        eprintln!("would activate the configuration...");
        _ = std::process::Command::new(out.join("dry-activate"))
            .arg(&out)
            .spawn()
            .map(|mut child| child.wait());

        // Handle the activation script requesting the restart or reload of a unit.

        if std::fs::exists(DRY_RESTART_BY_ACTIVATION_LIST_FILE)?
            || std::fs::exists(DRY_RELOAD_BY_ACTIVATION_LIST_FILE)?
        {
            eprintln!("WARN: restarting or reloading systemd units from the activation script is deprecated and will be removed in NixOS 26.11.");
        }

        for unit in std::fs::read_to_string(DRY_RESTART_BY_ACTIVATION_LIST_FILE)
            .unwrap_or_default()
            .lines()
        {
            let current_unit_file = Path::new("/etc/systemd/system").join(unit);
            let new_unit_file = toplevel.join("etc/systemd/system").join(unit);
            let mut base_unit = unit.to_string();
            let mut new_base_unit_file = new_unit_file.clone();

            // Detect template instances.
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
                    new_base_unit_file = toplevel.join("etc/systemd/system").join(&base_unit);
                }
            }

            let mut base_name = base_unit.as_str();
            if let Some(Some(new_base_name)) = UNIT_NAME_RE
                .captures(&base_unit)
                .map(|capture| capture.get(1).map(|first| first.as_str()))
            {
                base_name = new_base_name;
            }

            // Start units if they were not active previously
            if !current_active_units.contains_key(unit) {
                units_to_start.insert(unit.to_string(), ());
                continue;
            }

            handle_modified_unit(
                &toplevel,
                UnitScope::System,
                unit,
                base_name,
                &new_unit_file,
                &new_base_unit_file,
                None,
                &current_active_units,
                &mut units_to_stop,
                &mut units_to_start,
                &mut units_to_reload,
                &mut units_to_restart,
                &mut units_to_skip,
            )?;
        }

        remove_file_if_exists(DRY_RESTART_BY_ACTIVATION_LIST_FILE)
            .with_context(|| format!("Failed to remove {DRY_RESTART_BY_ACTIVATION_LIST_FILE}"))?;

        for unit in std::fs::read_to_string(DRY_RELOAD_BY_ACTIVATION_LIST_FILE)
            .unwrap_or_default()
            .lines()
        {
            if current_active_units.contains_key(unit)
                && !units_to_restart.contains_key(unit)
                && !units_to_stop.contains_key(unit)
            {
                units_to_reload.insert(unit.to_string(), ());
                record_unit(RELOAD_LIST_FILE, unit);
            }
        }

        remove_file_if_exists(DRY_RELOAD_BY_ACTIVATION_LIST_FILE)
            .with_context(|| format!("Failed to remove {DRY_RELOAD_BY_ACTIVATION_LIST_FILE}"))?;

        if restart_systemd {
            eprintln!("would restart systemd");
        }

        if !units_to_reload.is_empty() {
            let mut units = units_to_reload
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!("would reload the following units: {}", units.join(", "));
        }

        if !units_to_restart.is_empty() {
            let mut units = units_to_restart
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!("would restart the following units: {}", units.join(", "));
        }

        let units_to_start_filtered = filter_units(&units_to_filter, &units_to_start);
        if !units_to_start_filtered.is_empty() {
            let mut units = units_to_start_filtered
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!("would start the following units: {}", units.join(", "));
        }

        std::process::exit(0);
    }

    log::info!("switching to system configuration {}", toplevel.display());

    if !units_to_stop.is_empty() {
        if !units_to_stop_filtered.is_empty() {
            let mut units = units_to_stop_filtered
                .keys()
                .map(String::as_str)
                .collect::<Vec<&str>>();
            units.sort_by_key(|name| name.to_lowercase());
            eprintln!("stopping the following units: {}", units.join(", "));
        }

        for unit in units_to_stop.keys() {
            if let Ok(job_path) = systemd.stop_unit(unit, "replace") {
                let mut j = submitted_jobs.borrow_mut();
                j.insert(job_path.to_owned(), Job::Stop);
            };
        }

        block_on_jobs(&dbus_conn, &submitted_jobs)?;
    }

    if !units_to_skip.is_empty() {
        let mut units = units_to_skip
            .keys()
            .map(String::as_str)
            .collect::<Vec<&str>>();
        units.sort_by_key(|name| name.to_lowercase());
        eprintln!(
            "NOT restarting the following changed units: {}",
            units.join(", "),
        );
    }

    // Wait for all stop jobs to finish
    block_on_jobs(&dbus_conn, &submitted_jobs)?;

    let mut exit_code = 0;

    // Activate the new configuration (i.e., update /etc, make accounts, and so on).
    eprintln!("activating the configuration...");
    match std::process::Command::new(out.join("activate"))
        .arg(&out)
        .spawn()
        .map(|mut child| child.wait())
    {
        Ok(Ok(status)) if status.success() => {}
        Err(_) => {
            // allow toplevel to not have an activation script
        }
        _ => {
            eprintln!("Failed to run activate script");
            exit_code = 2;
        }
    }

    if std::fs::exists(RESTART_BY_ACTIVATION_LIST_FILE)?
        || std::fs::exists(RELOAD_BY_ACTIVATION_LIST_FILE)?
    {
        eprintln!("WARN: restarting or reloading systemd units from the activation script is deprecated and will be removed in NixOS 26.11.");
    }

    // Handle the activation script requesting the restart or reload of a unit.
    for unit in std::fs::read_to_string(RESTART_BY_ACTIVATION_LIST_FILE)
        .unwrap_or_default()
        .lines()
    {
        let (new_unit_file, base_unit, new_base_unit_file) = toplevel_unit_paths(&toplevel, unit);

        let mut base_name = base_unit.as_str();
        if let Some(Some(new_base_name)) = UNIT_NAME_RE
            .captures(&base_unit)
            .map(|capture| capture.get(1).map(|first| first.as_str()))
        {
            base_name = new_base_name;
        }

        // Start units if they were not active previously
        if !current_active_units.contains_key(unit) {
            units_to_start.insert(unit.to_string(), ());
            record_unit(START_LIST_FILE, unit);
            continue;
        }

        handle_modified_unit(
            &toplevel,
            UnitScope::System,
            unit,
            base_name,
            &new_unit_file,
            &new_base_unit_file,
            None,
            &current_active_units,
            &mut units_to_stop,
            &mut units_to_start,
            &mut units_to_reload,
            &mut units_to_restart,
            &mut units_to_skip,
        )?;
    }

    // We can remove the file now because it has been propagated to the other restart/reload files
    remove_file_if_exists(RESTART_BY_ACTIVATION_LIST_FILE)
        .with_context(|| format!("Failed to remove {RESTART_BY_ACTIVATION_LIST_FILE}"))?;

    for unit in std::fs::read_to_string(RELOAD_BY_ACTIVATION_LIST_FILE)
        .unwrap_or_default()
        .lines()
    {
        if current_active_units.contains_key(unit)
            && !units_to_restart.contains_key(unit)
            && !units_to_stop.contains_key(unit)
        {
            units_to_reload.insert(unit.to_string(), ());
            record_unit(RELOAD_LIST_FILE, unit);
        }
    }

    // We can remove the file now because it has been propagated to the other reload file
    remove_file_if_exists(RELOAD_BY_ACTIVATION_LIST_FILE)
        .with_context(|| format!("Failed to remove {RELOAD_BY_ACTIVATION_LIST_FILE}"))?;

    // The activation script may have replaced the /etc mount. Services whose mount namespaces
    // did not receive the replacement are stuck on the previous /etc and get a try-restart in the
    // restart phase below. Errors only produce warnings, the affected services then simply keep
    // the old /etc.
    match get_active_units(&systemd).and_then(|units| stale_etc_units(&units)) {
        Ok((stale_units, warnings)) => {
            for warning in warnings {
                eprintln!("warning: {warning:#}");
            }
            let (mut opted_out, mut scheduled): (Vec<String>, Vec<String>) = stale_units
                .into_iter()
                .partition(|unit| opts_out_of_stale_etc_restart(&toplevel, unit));
            if !scheduled.is_empty() {
                scheduled.sort_by_key(|name| name.to_lowercase());
                eprintln!(
                    "scheduling restart of the following units still using the previous /etc: {}",
                    scheduled.join(", ")
                );
                for unit in scheduled {
                    units_to_try_restart.insert(unit, ());
                }
            }
            if !opted_out.is_empty() {
                opted_out.sort_by_key(|name| name.to_lowercase());
                eprintln!(
                    "NOT restarting the following units still using the previous /etc: {}",
                    opted_out.join(", ")
                );
            }
        }
        Err(err) => {
            eprintln!("warning: failed to check for services using the previous /etc: {err:#}");
        }
    }

    // A try-restart supersedes a reload
    for unit in units_to_try_restart.keys() {
        if units_to_reload.remove(unit).is_some() {
            unrecord_unit(RELOAD_LIST_FILE, unit);
        }
    }

    // Restart systemd if necessary. Note that this is done using the current version of systemd,
    // just in case the new one has trouble communicating with the running pid 1.
    if restart_systemd {
        eprintln!("restarting systemd...");
        *systemd_is_reloading.borrow_mut() = true;
        _ = systemd.reexecute(); // we don't get a dbus reply here

        log::debug!("waiting for systemd restart to finish");

        let mut reexec_time_waited = Duration::from_secs(0);
        while *systemd_is_reloading.borrow() {
            _ = dbus_conn
                .process(DBUS_PROCESS_TIME)
                .context("Failed to process dbus messages")?;
            reexec_time_waited += DBUS_PROCESS_TIME;
            if reexec_time_waited >= DAEMON_RELOAD_TIMEOUT {
                anyhow::bail!(
                    "systemd daemon reexecute failed, timeout after {:?}",
                    DAEMON_RELOAD_TIMEOUT
                );
            }
        }
    }

    // Forget about previously failed services.
    systemd
        .reset_failed()
        .context("Failed to reset failed units")?;

    // Make systemd reload its units.
    *systemd_is_reloading.borrow_mut() = true;
    _ = systemd.reload(); // we don't get a dbus reply here
    log::debug!("waiting for systemd reload to finish");

    let mut reload_time_waited = Duration::from_secs(0);
    while *systemd_is_reloading.borrow() {
        _ = dbus_conn
            .process(DBUS_PROCESS_TIME)
            .context("Failed to process dbus messages")?;
        reload_time_waited += DBUS_PROCESS_TIME;
        if reload_time_waited >= DAEMON_RELOAD_TIMEOUT {
            anyhow::bail!(
                "systemd daemon reload failed, timeout after {:?}",
                DAEMON_RELOAD_TIMEOUT
            );
        }
    }

    dbus_conn
        .remove_match(reloading_token)
        .context("Failed to cleanup systemd Reloading match")?;

    // Reload user units
    match logind.list_users() {
        Err(err) => {
            eprintln!("Unable to list users with logind: {err}");
            exit_code = 4;
        }
        Ok(users) => {
            for (uid, name, _user_dbus_path) in users {
                // Derive GID and runtime path from the filesystem instead of querying
                // logind via D-Bus, which races against logind's async GC of user
                // objects (list_users snapshot → Properties::get hits UnknownObject).
                // /run/user/<uid> exists iff the user manager is active (BindsTo= on
                // user@.service), so stat() is an atomic, race-free liveness check.
                let runtime_path = PathBuf::from(format!("/run/user/{uid}"));
                let metadata = match std::fs::metadata(&runtime_path) {
                    Ok(m) => m,
                    Err(err) if err.kind() == std::io::ErrorKind::NotFound => {
                        eprintln!(
                            "skipping user {name}: {} not found \
                             (user manager not running)",
                            runtime_path.display()
                        );
                        continue;
                    }
                    Err(err) => {
                        eprintln!(
                            "warning: failed to stat {} for user {name}; \
                             skipping: {err}",
                            runtime_path.display()
                        );
                        exit_code = 4;
                        continue;
                    }
                };

                eprintln!("reloading user units for {name}...");
                let myself = Path::new("/proc/self/exe")
                    .canonicalize()
                    .context("Failed to get full path to /proc/self/exe")?;

                log::debug!("Performing user switch for {name}");
                let status = std::process::Command::new(&myself)
                    .uid(uid)
                    .gid(metadata.gid())
                    .env_clear()
                    .env("XDG_RUNTIME_DIR", runtime_path)
                    .env("__NIXOS_SWITCH_TO_CONFIGURATION_PARENT_EXE", &myself)
                    .env("TOPLEVEL", &toplevel)
                    .env("OLD_TOPLEVEL", &old_toplevel)
                    .env("NIXOS_ACTION", Into::<&'static str>::into(action))
                    .spawn()
                    .with_context(|| format!("Failed to spawn user activation for {name}"))?
                    .wait()
                    .with_context(|| format!("Failed to run user activation for {name}"))?;
                if !status.success() {
                    eprintln!("warning: user activation for {name} failed");
                    exit_code = 4;
                }
            }
        }
    }

    // Restart sysinit-reactivation.target. This target only exists to restart services ordered
    // before sysinit.target. We cannot use X-StopOnReconfiguration to restart sysinit.target
    // because then ALL services of the system would be restarted since all normal services have a
    // default dependency on sysinit.target. sysinit-reactivation.target ensures that services
    // ordered BEFORE sysinit.target get re-started in the correct order. Ordering between these
    // services is respected.
    eprintln!("restarting {SYSINIT_REACTIVATION_TARGET}");
    match systemd.restart_unit(SYSINIT_REACTIVATION_TARGET, "replace") {
        Ok(job_path) => {
            let mut jobs = submitted_jobs.borrow_mut();
            jobs.insert(job_path, Job::Restart);
        }
        Err(err) => {
            eprintln!("Failed to restart {SYSINIT_REACTIVATION_TARGET}: {err}");
            exit_code = 4;
        }
    }

    // Wait for the restart job of sysinit-reactivation.service to finish
    block_on_jobs(&dbus_conn, &submitted_jobs)?;

    // Before reloading we need to ensure that the units are still active. They may have been
    // deactivated because one of their requirements got stopped. If they are inactive but should
    // have been reloaded, the user probably expects them to be started.
    if !units_to_reload.is_empty() {
        for (unit, _) in units_to_reload.clone() {
            if !unit_is_active(&dbus_conn, &unit)? {
                // Figure out if we need to start the unit. We skip units that are not found in the
                // NixOS-managed /etc/systemd/system directory (e.g. mount units that are generated
                // from /etc/fstab).
                if parse_unit(
                    toplevel.join("etc/systemd/system").join(&unit).as_path(),
                    toplevel.join("etc/systemd/system").join(&unit).as_path(),
                )
                .map(|unit_info| {
                    !parse_systemd_bool(Some(&unit_info), "Unit", "RefuseManualStart", false)
                        || parse_systemd_bool(Some(&unit_info), "Unit", "X-OnlyManualStart", false)
                })
                .unwrap_or_default()
                {
                    units_to_start.insert(unit.clone(), ());
                    record_unit(START_LIST_FILE, &unit);
                }

                // Don't reload the unit, reloading would fail
                units_to_reload.remove(&unit);
                unrecord_unit(RELOAD_LIST_FILE, &unit);
            }
        }
    }

    // Reload units that need it. This includes remounting changed mount units.
    if !units_to_reload.is_empty() {
        let mut units = units_to_reload
            .keys()
            .map(String::as_str)
            .collect::<Vec<&str>>();
        units.sort_by_key(|name| name.to_lowercase());
        eprintln!("reloading the following units: {}", units.join(", "));

        for unit in units {
            match systemd.reload_unit(unit, "replace") {
                Ok(job_path) => {
                    submitted_jobs
                        .borrow_mut()
                        .insert(job_path.clone(), Job::Reload);
                }
                Err(err) => {
                    eprintln!("Failed to reload {unit}: {err}");
                    exit_code = 4;
                }
            }
        }

        block_on_jobs(&dbus_conn, &submitted_jobs)?;

        remove_file_if_exists(RELOAD_LIST_FILE)
            .with_context(|| format!("Failed to remove {RELOAD_LIST_FILE}"))?;
    }

    // Restart changed services (those that have to be restarted rather than stopped and started).
    if !units_to_restart.is_empty() {
        let mut units = units_to_restart
            .keys()
            .map(String::as_str)
            .collect::<Vec<&str>>();
        units.sort_by_key(|name| name.to_lowercase());
        eprintln!("restarting the following units: {}", units.join(", "));

        for unit in units {
            match systemd.restart_unit(unit, "replace") {
                Ok(job_path) => {
                    let mut jobs = submitted_jobs.borrow_mut();
                    jobs.insert(job_path, Job::Restart);
                }
                Err(err) => {
                    eprintln!("Failed to restart {unit}: {err}");
                    exit_code = 4;
                }
            }
        }

        block_on_jobs(&dbus_conn, &submitted_jobs)?;

        remove_file_if_exists(RESTART_LIST_FILE)
            .with_context(|| format!("Failed to remove {RESTART_LIST_FILE}"))?;
    }

    // Try-restart the queued units. TryRestartUnit only restarts units that are still running,
    // so a unit that stopped since it was queued is not started by accident. Units the switch
    // already acts on are skipped, they get their new state from that anyway. Failures are not
    // worth failing the switch over.
    let mut try_restart_units = units_to_try_restart
        .keys()
        .filter(|unit| {
            !units_to_restart.contains_key(*unit)
                && !units_to_stop.contains_key(*unit)
                && !units_to_start.contains_key(*unit)
        })
        .map(String::as_str)
        .collect::<Vec<&str>>();
    if !try_restart_units.is_empty() {
        try_restart_units.sort_by_key(|name| name.to_lowercase());
        eprintln!(
            "try-restarting the following units: {}",
            try_restart_units.join(", ")
        );

        for unit in try_restart_units {
            match systemd.try_restart_unit(unit, "replace") {
                Ok(job_path) => {
                    let mut jobs = submitted_jobs.borrow_mut();
                    jobs.insert(job_path, Job::Restart);
                }
                Err(err) => {
                    eprintln!("warning: failed to restart {unit}: {err}");
                }
            }
        }

        block_on_jobs(&dbus_conn, &submitted_jobs)?;
    }

    remove_file_if_exists(TRY_RESTART_LIST_FILE)
        .with_context(|| format!("Failed to remove {TRY_RESTART_LIST_FILE}"))?;

    // Start all active targets, as well as changed units we stopped above. The latter is necessary
    // because some may not be dependencies of the targets (i.e., they were manually started).
    // FIXME: detect units that are symlinks to other units.  We shouldn't start both at the same
    // time because we'll get a "Failed to add path to set" error from systemd.
    let units_to_start_filtered = filter_units(&units_to_filter, &units_to_start);
    if !units_to_start_filtered.is_empty() {
        let mut units = units_to_start_filtered
            .keys()
            .map(String::as_str)
            .collect::<Vec<&str>>();
        units.sort_by_key(|name| name.to_lowercase());
        eprintln!("starting the following units: {}", units.join(", "));
    }

    for unit in units_to_start.keys() {
        match systemd.start_unit(unit, "replace") {
            Ok(job_path) => {
                let mut jobs = submitted_jobs.borrow_mut();
                jobs.insert(job_path, Job::Start);
            }
            Err(err) => {
                eprintln!("Failed to start {unit}: {err}");
                exit_code = 4;
            }
        }
    }

    block_on_jobs(&dbus_conn, &submitted_jobs)?;

    remove_file_if_exists(START_LIST_FILE)
        .with_context(|| format!("Failed to remove {START_LIST_FILE}"))?;

    for (unit, job, result) in finished_jobs.borrow().values() {
        match result.as_str() {
            "timeout" | "failed" | "dependency" => {
                eprintln!("Failed to {job} {unit}");
                exit_code = 4;
            }
            _ => {}
        }
    }

    dbus_conn
        .remove_match(job_removed_token)
        .context("Failed to cleanup systemd job match")?;

    // Print failed and new units.
    let mut failed_units = Vec::new();
    let mut new_units = Vec::new();

    // NOTE: We want switch-to-configuration to be able to report to the user any units that failed
    // to start or units that systemd had to restart due to having previously failed. This is
    // inherently a race condition between how long our program takes to run and how long the unit
    // in question takes to potentially fail. The amount of time we wait for new messages on the
    // bus to settle is purely tuned so that this program is compatible with the Perl
    // implementation.
    //
    // Wait for events from systemd to settle. process() will return true if we have received any
    // messages on the bus.
    let mut waited = Duration::from_millis(0);
    let wait_interval = Duration::from_millis(250);
    let max_wait = Duration::from_secs(90);
    log::debug!("waiting for systemd events to settle");
    while dbus_conn.process(wait_interval).unwrap_or_default() {
        waited += wait_interval;
        if waited >= max_wait {
            log::debug!("timed out waiting systemd events to settle");
            break;
        }
    }

    let new_active_units = get_active_units(&systemd)?;

    for (unit, unit_state) in new_active_units {
        if &unit_state.state == "failed" {
            failed_units.push(unit);
            continue;
        }

        if unit_state.substate == "auto-restart" && unit.ends_with(".service") {
            // A unit in auto-restart substate is a failure *if* it previously failed to start
            let unit_object_path = systemd
                .get_unit(&unit)
                .with_context(|| format!("Failed to get unit info for {unit}"))?;
            let exec_main_status: i32 = dbus_conn
                .with_proxy(
                    "org.freedesktop.systemd1",
                    unit_object_path,
                    Duration::from_millis(5000),
                )
                .get("org.freedesktop.systemd1.Service", "ExecMainStatus")
                .with_context(|| format!("Failed to get ExecMainStatus for {unit}"))?;

            if exec_main_status != 0 {
                failed_units.push(unit);
                continue;
            }
        }

        // Ignore scopes since they are not managed by this script but rather created and managed
        // by third-party services via the systemd dbus API. This only lists units that are not
        // failed (including ones that are in auto-restart but have not failed previously)
        if unit_state.state != "failed"
            && !current_active_units.contains_key(&unit)
            && !unit.ends_with(".scope")
        {
            new_units.push(unit);
        }
    }

    if !new_units.is_empty() {
        new_units.sort_by_key(|name| name.to_lowercase());
        eprintln!(
            "the following new units were started: {}",
            new_units.join(", ")
        );
    }

    if !failed_units.is_empty() {
        failed_units.sort_by_key(|name| name.to_lowercase());
        eprintln!(
            "warning: the following units failed: {}",
            failed_units.join(", ")
        );
        _ = std::process::Command::new(new_systemd.join("bin/systemctl"))
            .arg("status")
            .arg("--no-pager")
            .arg("--full")
            .args(failed_units)
            .spawn()
            .map(|mut child| child.wait());

        exit_code = 4;
    }

    if exit_code == 0 {
        log::info!(
            "finished switching to system configuration {}",
            toplevel.display()
        );
    } else {
        log::error!(
            "switching to system configuration {} failed (status {})",
            toplevel.display(),
            exit_code
        );
    }

    std::process::exit(exit_code);
}

fn main() -> anyhow::Result<()> {
    match std::env::var("__NIXOS_SWITCH_TO_CONFIGURATION_PARENT_EXE").ok() {
        Some(parent_exe) => do_user_switch(parent_exe),
        None => {
            let mut args = std::env::args();
            let argv0 = args.next().ok_or(anyhow!("no argv[0]"))?;
            let argv0 = argv0
                .split(std::path::MAIN_SEPARATOR_STR)
                .last()
                .unwrap_or("switch-to-configuration");

            let Some(Ok(action)) = args.next().map(|a| Action::from_str(&a)) else {
                usage(argv0);
            };

            if unsafe { nix::libc::geteuid() } == 0 {
                do_system_switch(action)
            } else {
                bail!("{} must be run as the root user", argv0);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use std::{
        collections::HashMap,
        os::unix::fs::symlink,
        path::{Path, PathBuf},
    };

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
        super::loaded_from(fragment.to_str().unwrap(), super::UnitScope::User, toplevel)
    }

    #[test]
    fn path_in_toplevel() {
        let toplevel = Path::new("/nix/store/abc-nixos-system");
        for (path, expected) in [
            (
                "/run/current-system/sw/share/systemd/user/foo.service",
                "/nix/store/abc-nixos-system/sw/share/systemd/user/foo.service",
            ),
            (
                "/etc/profiles/per-user/alice/share/systemd/user/foo.service",
                "/nix/store/abc-nixos-system/etc/profiles/per-user/alice/share/systemd/user/foo.service",
            ),
            (
                "/home/alice/.config/systemd/user/foo.service",
                "/home/alice/.config/systemd/user/foo.service",
            ),
            ("/etcetera/foo.service", "/etcetera/foo.service"),
        ] {
            assert_eq!(
                super::path_in_toplevel(toplevel, Path::new(path)),
                Path::new(expected)
            );
        }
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

    #[test]
    fn parse_fstab() {
        {
            let (filesystems, swaps) = super::parse_fstab(std::io::Cursor::new(""));
            assert!(filesystems.is_empty());
            assert!(swaps.is_empty());
        }

        {
            let (filesystems, swaps) = super::parse_fstab(std::io::Cursor::new(
                r#"\
invalid
                    "#,
            ));
            assert!(filesystems.is_empty());
            assert!(swaps.is_empty());
        }

        {
            let (filesystems, swaps) = super::parse_fstab(std::io::Cursor::new(
                r#"\
# This is a generated file.  Do not edit!
#
# To make changes, edit the fileSystems and swapDevices NixOS options
# in your /etc/nixos/configuration.nix file.
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>

# Filesystems.
/dev/mapper/root / btrfs x-initrd.mount,compress=zstd,noatime,defaults 0 0
/dev/disk/by-partlabel/BOOT /boot vfat x-systemd.automount 0 2
/dev/disk/by-partlabel/home /home ext4 defaults 0 2
/dev/mapper/usr /nix/.ro-store erofs x-initrd.mount,ro 0 2


# Swap devices.
                    "#,
            ));
            assert_eq!(filesystems.len(), 4);
            assert_eq!(swaps.len(), 0);
            let home_fs = filesystems.get("/home").unwrap();
            assert_eq!(home_fs.fs_type, "ext4");
            assert_eq!(home_fs.device, "/dev/disk/by-partlabel/home");
            assert_eq!(home_fs.options, "defaults");
        }
    }

    #[test]
    fn filter_units() {
        assert_eq!(
            super::filter_units(&HashMap::from([]), &HashMap::from([])),
            HashMap::from([])
        );

        assert_eq!(
            super::filter_units(
                &HashMap::from([("foo".to_string(), ())]),
                &HashMap::from([("foo".to_string(), ()), ("bar".to_string(), ())])
            ),
            HashMap::from([("bar".to_string(), ())])
        );
    }

    #[test]
    fn compare_units() {
        {
            assert!(
                super::compare_units(&HashMap::from([]), &HashMap::from([]))
                    == super::UnitComparison::Equal
            );

            assert!(
                super::compare_units(
                    &HashMap::from([("Unit".to_string(), HashMap::from([]))]),
                    &HashMap::from([])
                ) == super::UnitComparison::Equal
            );

            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([(
                            "X-Reload-Triggers".to_string(),
                            vec!["foobar".to_string()]
                        )])
                    )]),
                    &HashMap::from([])
                ) == super::UnitComparison::Equal
            );
        }

        {
            assert!(
                super::compare_units(
                    &HashMap::from([("foobar".to_string(), HashMap::from([]))]),
                    &HashMap::from([])
                ) == super::UnitComparison::UnequalNeedsRestart
            );

            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Mount".to_string(),
                        HashMap::from([("Options".to_string(), vec![])])
                    )]),
                    &HashMap::from([(
                        "Mount".to_string(),
                        HashMap::from([("Options".to_string(), vec!["ro".to_string()])])
                    )])
                ) == super::UnitComparison::UnequalNeedsReload
            );
        }

        {
            assert!(
                super::compare_units(
                    &HashMap::from([]),
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([(
                            "X-Reload-Triggers".to_string(),
                            vec!["foobar".to_string()]
                        )])
                    )])
                ) == super::UnitComparison::UnequalNeedsReload
            );

            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([(
                            "X-Reload-Triggers".to_string(),
                            vec!["foobar".to_string()]
                        )])
                    )]),
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([(
                            "X-Reload-Triggers".to_string(),
                            vec!["barfoo".to_string()]
                        )])
                    )])
                ) == super::UnitComparison::UnequalNeedsReload
            );

            assert!(
                super::compare_units(
                    &HashMap::from([]),
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecReload".to_string(), vec!["foobar".to_string()])])
                    )])
                ) == super::UnitComparison::UnequalNeedsReload
            );

            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecReload".to_string(), vec!["foobar".to_string()])])
                    )]),
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecReload".to_string(), vec!["barfoo".to_string()])])
                    )])
                ) == super::UnitComparison::UnequalNeedsReload
            );

            // New [Service] section while [Unit] already existed: must inspect
            // the [Service] section, not the (unchanged) [Unit] one.
            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([("Description".to_string(), vec!["x".to_string()])])
                    )]),
                    &HashMap::from([
                        (
                            "Unit".to_string(),
                            HashMap::from([("Description".to_string(), vec!["x".to_string()])])
                        ),
                        (
                            "Service".to_string(),
                            HashMap::from([("ExecStart".to_string(), vec!["y".to_string()])])
                        ),
                    ]),
                ) == super::UnitComparison::UnequalNeedsRestart
            );
            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Unit".to_string(),
                        HashMap::from([("Description".to_string(), vec!["x".to_string()])])
                    )]),
                    &HashMap::from([
                        (
                            "Unit".to_string(),
                            HashMap::from([("Description".to_string(), vec!["x".to_string()])])
                        ),
                        (
                            "Service".to_string(),
                            HashMap::from([("ExecReload".to_string(), vec!["y".to_string()])])
                        ),
                    ]),
                ) == super::UnitComparison::UnequalNeedsReload
            );

            // ExecReload removed: running process is unaffected and the new
            // unit cannot be reloaded, so no action is needed.
            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([
                            ("ExecStart".to_string(), vec!["x".to_string()]),
                            ("ExecReload".to_string(), vec!["y".to_string()]),
                        ])
                    )]),
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecStart".to_string(), vec!["x".to_string()])])
                    )]),
                ) == super::UnitComparison::Equal
            );
            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecReload".to_string(), vec!["y".to_string()])])
                    )]),
                    &HashMap::from([]),
                ) == super::UnitComparison::Equal
            );

            // ExecReload added to an existing [Service] section
            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([("ExecStart".to_string(), vec!["x".to_string()])])
                    )]),
                    &HashMap::from([(
                        "Service".to_string(),
                        HashMap::from([
                            ("ExecStart".to_string(), vec!["x".to_string()]),
                            ("ExecReload".to_string(), vec!["y".to_string()]),
                        ])
                    )]),
                ) == super::UnitComparison::UnequalNeedsReload
            );

            assert!(
                super::compare_units(
                    &HashMap::from([(
                        "Mount".to_string(),
                        HashMap::from([("Type".to_string(), vec!["ext4".to_string()])])
                    )]),
                    &HashMap::from([(
                        "Mount".to_string(),
                        HashMap::from([("Type".to_string(), vec!["btrfs".to_string()])])
                    )])
                ) == super::UnitComparison::UnequalNeedsRestart
            );
        }
    }

    #[test]
    fn parse_systemd_ini() {
        // Ensure we don't attempt to unescape content in unit files.
        // https://github.com/NixOS/nixpkgs/issues/315602
        {
            let mut unit_info = HashMap::new();

            let test_unit = std::io::Cursor::new(
                r#"[Unit]
After=dev-disk-by\x2dlabel-root.device
"#,
            );
            super::parse_systemd_ini(&mut unit_info, test_unit).unwrap();

            assert_eq!(
                unit_info
                    .get("Unit")
                    .unwrap()
                    .get("After")
                    .unwrap()
                    .first()
                    .unwrap(),
                "dev-disk-by\\x2dlabel-root.device"
            );
        }
    }

    fn unit_info(
        sections: &[(&str, &[(&str, &str)])],
    ) -> HashMap<String, HashMap<String, Vec<String>>> {
        sections
            .iter()
            .map(|(section, kvs)| {
                (
                    section.to_string(),
                    kvs.iter()
                        .map(|(k, v)| (k.to_string(), vec![v.to_string()]))
                        .collect(),
                )
            })
            .collect()
    }

    #[test]
    fn migration_action_for_active_unit() {
        use super::MigrationAction;

        // Plain service: restart.
        assert_eq!(
            MigrationAction::for_active_unit("foo.service", &unit_info(&[])),
            MigrationAction::Restart
        );

        // reloadIfChanged must reload, not restart.
        assert_eq!(
            MigrationAction::for_active_unit(
                "foo.service",
                &unit_info(&[("Service", &[("X-ReloadIfChanged", "true")])])
            ),
            MigrationAction::Reload
        );

        // X-RestartIfChanged=false (restartIfChanged = false) must skip.
        assert_eq!(
            MigrationAction::for_active_unit(
                "foo.service",
                &unit_info(&[("Service", &[("X-RestartIfChanged", "false")])])
            ),
            MigrationAction::Skip
        );

        // RefuseManualStop must skip.
        assert_eq!(
            MigrationAction::for_active_unit(
                "foo.service",
                &unit_info(&[("Unit", &[("RefuseManualStop", "yes")])])
            ),
            MigrationAction::Skip
        );

        // X-OnlyManualStart must skip.
        assert_eq!(
            MigrationAction::for_active_unit(
                "foo.service",
                &unit_info(&[("Unit", &[("X-OnlyManualStart", "yes")])])
            ),
            MigrationAction::Skip
        );

        // Units that cannot be restarted directly must skip.
        for unit in [
            "sysinit.target",
            "basic.target",
            "multi-user.target",
            "graphical.target",
            "foo.path",
            "bar.slice",
        ] {
            assert_eq!(
                MigrationAction::for_active_unit(unit, &unit_info(&[])),
                MigrationAction::Skip,
                "{unit}"
            );
        }
    }

    #[test]
    fn migration_action_for_stopped_unit() {
        use super::MigrationAction;

        assert_eq!(
            MigrationAction::for_stopped_unit(&unit_info(&[])),
            MigrationAction::Start
        );
        assert_eq!(
            MigrationAction::for_stopped_unit(&unit_info(&[(
                "Unit",
                &[("RefuseManualStart", "true")]
            )])),
            MigrationAction::Skip
        );
        assert_eq!(
            MigrationAction::for_stopped_unit(&unit_info(&[(
                "Unit",
                &[("X-OnlyManualStart", "true")]
            )])),
            MigrationAction::Skip
        );
    }
}
