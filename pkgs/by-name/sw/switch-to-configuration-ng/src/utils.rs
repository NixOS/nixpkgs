use std::collections::HashMap;
use std::path::{Path, PathBuf};

use anyhow::{bail, Context, Result};

use crate::action::Action;

/// Parses the key-value pairs of `/etc/os-release`.
/// Absence or emptiness of the file become the empty map.
/// Failure to read returns an error Result.
pub fn parse_os_release() -> Result<HashMap<String, String>> {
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

pub fn do_pre_switch_check(command: &str, toplevel: &Path, action: &Action) -> Result<()> {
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

pub fn do_install_bootloader(command: &str, toplevel: &Path) -> Result<()> {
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

pub extern "C" fn handle_sigpipe(_signal: nix::libc::c_int) {}

pub fn required_env(var: &str) -> anyhow::Result<String> {
    std::env::var(var).with_context(|| format!("missing required environment variable ${var}"))
}

pub fn remove_file_if_exists(p: impl AsRef<Path>) -> std::io::Result<()> {
    match std::fs::remove_file(p) {
        Err(err) if err.kind() != std::io::ErrorKind::NotFound => Err(err),
        _ => Ok(()),
    }
}

/// Where `path` on the running system would point if `toplevel` were active.
pub fn path_in_toplevel(toplevel: &Path, path: &Path) -> PathBuf {
    if let Ok(rest) = path.strip_prefix("/run/current-system") {
        toplevel.join(rest)
    } else if let Ok(rest) = path.strip_prefix("/etc") {
        toplevel.join("etc").join(rest)
    } else {
        path.to_path_buf()
    }
}

/// Allow for this switch-to-configuration to remain consistent with the perl implementation.
/// Perl's "die" uses errno to set the exit code: https://perldoc.perl.org/perlvar#%24%21
pub fn die() -> ! {
    let code = match std::io::Error::last_os_error().raw_os_error().unwrap_or(1) {
        // Ensure that even if errno did not point to a helpful error code, we still have a
        // non-zero exit code
        0 => 1,
        other => other,
    };

    std::process::exit(code);
}

#[cfg(test)]
mod tests {
    use std::path::Path;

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
}
