use std::{
    env, fs,
    os::unix::fs::PermissionsExt,
    path::{Path, PathBuf},
};

use anyhow::{Context, Result, bail};
use pathrs::{Root, flags::RenameFlags};

use crate::{config::Config, fs::atomic_symlink};

/// Entrypoint for the `activate` binary.
///
/// Activate a `NixOS` system configuration on the running system.
pub fn activate_main() -> Result<()> {
    let args: Vec<String> = env::args().collect();

    if args.len() != 2 {
        bail!("Usage: {} <toplevel>", args[0]);
    }

    // Canonicalize so /run/current-system points at the resolved store path.
    let toplevel = fs::canonicalize(&args[1])
        .with_context(|| format!("Failed to canonicalize toplevel path {}", args[1]))?;

    let config =
        Config::from_toplevel(&toplevel, "/").context("Failed to load nixos-init config")?;

    activate("/", &toplevel, &config)
}

/// Activate the system.
///
/// This runs both during boot and during re-activation initiated by switch-to-configuration.
pub fn activate(prefix: &str, toplevel: impl AsRef<Path>, config: &Config) -> Result<()> {
    log::info!("Setting up /run/current-system...");
    let system_path = PathBuf::from(prefix).join("run/current-system");
    atomic_symlink(&toplevel, system_path)?;

    if let Some(modprobe_binary) = &config.modprobe_binary {
        log::info!("Setting up modprobe...");
        setup_modprobe(modprobe_binary)?;
    } else {
        log::info!("No modprobe binary provided. Not setting up modprobe.");
    }

    if let Some(firmware) = &config.firmware {
        log::info!("Setting up firmware search paths...");
        setup_firmware_search_path(firmware)?;
    } else {
        log::info!("No firmware path provided. Not setting up firmware search paths.");
    }

    setup_usr_layout(
        prefix,
        config.env_binary.as_deref(),
        config.sh_binary.as_deref(),
    )
}

/// Set up `/usr/bin/env`, `/usr/bin/sh` and the `/bin` symlink.
///
/// `None` leaves the path alone and an empty string removes it. `/usr` is only touched when at
/// least one of them is managed, so systems without a writable `/usr` (e.g. verity) or with a
/// `/usr/bin` provided by a filesystem (e.g. envfs) can opt out.
fn setup_usr_layout(prefix: &str, env_binary: Option<&str>, sh_binary: Option<&str>) -> Result<()> {
    if env_binary.is_some() || sh_binary.is_some() {
        log::info!("Setting up /usr/bin...");
        setup_usrbin(prefix)?;
    }

    match env_binary {
        None => log::info!("/usr/bin/env not managed by nixos-init."),
        Some("") => {
            log::info!("Removing /usr/bin/env...");
            remove_usrbinenv(prefix)?;
        }
        Some(path) => {
            log::info!("Setting up /usr/bin/env...");
            setup_usrbinenv(prefix, path)?;
        }
    }

    match sh_binary {
        None => {
            log::info!("/bin/sh not managed by nixos-init.");
            return Ok(());
        }
        Some("") => {
            log::info!("Removing /bin/sh...");
            remove_binsh(prefix)?;
        }
        Some(path) => {
            log::info!("Setting up /bin/sh...");
            setup_binsh(prefix, path)?;
        }
    }

    log::info!("Setting up /bin...");
    setup_bin_symlink(prefix)
}

/// Create `/usr/bin` if it doesn't exist.
///
/// The mode is only set on a newly created directory, so an existing directory or mount (e.g.
/// envfs) is left alone.
fn setup_usrbin(prefix: &str) -> Result<()> {
    let usrbin_path = PathBuf::from(prefix).join("usr/bin");
    if usrbin_path.exists() {
        return Ok(());
    }
    fs::create_dir_all(&usrbin_path).context("Failed to create /usr/bin")?;
    fs::set_permissions(&usrbin_path, fs::Permissions::from_mode(0o755))
        .context("Failed to set permissions on /usr/bin")
}

/// Setup modprobe so that the kernel can find the wrapped binary.
///
/// See <https://docs.kernel.org/admin-guide/sysctl/kernel.html#modprobe>
fn setup_modprobe(modprobe_binary: impl AsRef<Path>) -> Result<()> {
    // This uses the procfs setup in the initrd, which is fine because it points to the same kernel
    // a procfs in a chroot would.
    const MODPROBE_PATH: &str = "/proc/sys/kernel/modprobe";

    if Path::new(MODPROBE_PATH).exists() {
        fs::write(
            MODPROBE_PATH,
            modprobe_binary.as_ref().as_os_str().as_encoded_bytes(),
        )
        .with_context(|| {
            format!(
                "Failed to populate modprobe path with {}",
                modprobe_binary.as_ref().display()
            )
        })?;
    } else {
        log::info!("{MODPROBE_PATH} doesn't exist. Not populating it...");
    }

    Ok(())
}

/// Setup the firmware search path so that the kernel can find the firmware.
///
/// See <https://www.kernel.org/doc/html/latest/driver-api/firmware/fw_search_path.html>
fn setup_firmware_search_path(firmware: impl AsRef<Path>) -> Result<()> {
    // This uses the sysfs setup in the initrd, which is fine because it points to the same kernel
    // a procfs in a chroot would.
    const FIRMWARE_SERCH_PATH: &str = "/sys/module/firmware_class/parameters/path";

    if Path::new(FIRMWARE_SERCH_PATH).exists() {
        fs::write(
            FIRMWARE_SERCH_PATH,
            firmware.as_ref().as_os_str().as_encoded_bytes(),
        )
        .with_context(|| {
            format!(
                "Failed to populate firmware search path with {}",
                firmware.as_ref().display()
            )
        })?;
    } else {
        log::info!("{FIRMWARE_SERCH_PATH} doesn't exist. Not populating it...");
    }

    Ok(())
}

/// Setup `/usr/bin/env`.
///
/// We have to setup `/usr` for `NixOS` to work.
///
/// We do this here accidentally. `/usr/bin/env` is currently load-bearing for `NixOS`.
fn setup_usrbinenv(prefix: &str, env_binary: impl AsRef<Path>) -> Result<()> {
    let usrbin_path = PathBuf::from(prefix).join("usr/bin");
    atomic_symlink(&env_binary, usrbin_path.join("env"))
}

/// Remove `/usr/bin/env`.
///
/// `/usr/bin` itself is kept by `setup_usrbin` so that `/usr` is never empty, which systemd
/// treats as a fatal boot error.
fn remove_usrbinenv(prefix: &str) -> Result<()> {
    remove_if_exists(&PathBuf::from(prefix).join("usr/bin/env"))
}

/// Setup /bin/sh.
///
/// `/bin/sh` is an essential part of a Linux system as this path is hardcoded in the `system()` call
/// from libc. See `man systemd(3)`.
///
/// The actual symlink lives in `/usr/bin` and `/bin` is a symlink to `usr/bin`. Otherwise systemd
/// taints the system with `unmerged-usr`.
fn setup_binsh(prefix: &str, sh_binary: impl AsRef<Path>) -> Result<()> {
    let usrbin_path = PathBuf::from(prefix).join("usr/bin");
    atomic_symlink(&sh_binary, usrbin_path.join("sh"))
}

/// Remove `/bin/sh`.
///
/// The symlink lives in `/usr/bin`. A `sh` left in an old `/bin` directory is removed when
/// `setup_bin_symlink` migrates it.
fn remove_binsh(prefix: &str) -> Result<()> {
    remove_if_exists(&PathBuf::from(prefix).join("usr/bin/sh"))
}

fn remove_if_exists(path: &Path) -> Result<()> {
    match fs::remove_file(path) {
        Ok(()) => Ok(()),
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => Ok(()),
        Err(e) => Err(e).with_context(|| format!("Failed to remove {}", path.display())),
    }
}

/// Make `/bin` a symlink to `usr/bin`.
///
/// Older generations created `/bin` as a directory that only contains `sh`. Atomically exchange it
/// with the symlink so that `/bin/sh` never disappears.
fn setup_bin_symlink(prefix: &str) -> Result<()> {
    let bin_path = PathBuf::from(prefix).join("bin");

    if bin_path.is_symlink() || !bin_path.is_dir() {
        return atomic_symlink("usr/bin", bin_path);
    }

    let tmp_path = PathBuf::from(prefix).join(".bin.tmp");
    std::os::unix::fs::symlink("usr/bin", &tmp_path)
        .with_context(|| format!("Failed to create {}", tmp_path.display()))?;
    Root::open(prefix)
        .with_context(|| format!("Failed to open prefix {prefix}"))?
        .rename(".bin.tmp", "bin", RenameFlags::RENAME_EXCHANGE)
        .context("Failed to exchange /bin with a symlink")?;
    // /bin is already migrated at this point, so failing to clean up must not fail the boot.
    if let Err(err) = fs::remove_file(tmp_path.join("sh")).and_then(|()| fs::remove_dir(&tmp_path))
    {
        log::warn!("Failed to remove old /bin at {}: {err}", tmp_path.display());
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    use tempfile::tempdir;

    const SH: &str = "/nix/store/xxx-bash/bin/sh";
    const ENV: &str = "/nix/store/xxx-coreutils/bin/env";

    #[test]
    fn binsh_migrates_bin_dir() -> Result<()> {
        let prefix = tempdir()?;
        fs::create_dir(prefix.path().join("bin"))?;
        std::os::unix::fs::symlink(SH, prefix.path().join("bin/sh"))?;

        setup_usr_layout(prefix.path().to_str().unwrap(), None, Some(SH))?;

        assert_eq!(
            fs::read_link(prefix.path().join("bin"))?,
            Path::new("usr/bin")
        );
        assert_eq!(
            fs::read_link(prefix.path().join("usr/bin/sh"))?,
            Path::new(SH)
        );
        assert!(!prefix.path().join(".bin.tmp").exists());
        Ok(())
    }

    #[test]
    fn no_sh_leaves_usr_and_bin_alone() -> Result<()> {
        let prefix = tempdir()?;

        setup_usr_layout(prefix.path().to_str().unwrap(), None, None)?;

        assert!(!prefix.path().join("usr").exists());
        assert!(!prefix.path().join("bin").exists());
        Ok(())
    }

    #[test]
    fn env_only_creates_usrbin() -> Result<()> {
        let prefix = tempdir()?;

        setup_usr_layout(prefix.path().to_str().unwrap(), Some(ENV), None)?;

        assert_eq!(
            fs::read_link(prefix.path().join("usr/bin/env"))?,
            Path::new(ENV)
        );
        assert!(!prefix.path().join("bin").exists());
        Ok(())
    }

    #[test]
    fn usrbin_keeps_existing_mode() -> Result<()> {
        let prefix = tempdir()?;
        let usrbin = prefix.path().join("usr/bin");
        fs::create_dir_all(&usrbin)?;
        fs::set_permissions(&usrbin, fs::Permissions::from_mode(0o700))?;

        setup_usrbin(prefix.path().to_str().unwrap())?;

        assert_eq!(fs::metadata(&usrbin)?.permissions().mode() & 0o777, 0o700);
        Ok(())
    }

    #[test]
    fn usrbin_created_with_mode() -> Result<()> {
        let prefix = tempdir()?;

        setup_usrbin(prefix.path().to_str().unwrap())?;

        let usrbin = prefix.path().join("usr/bin");
        assert_eq!(fs::metadata(&usrbin)?.permissions().mode() & 0o777, 0o755);
        Ok(())
    }

    #[test]
    fn remove_binsh_migrates_bin_dir() -> Result<()> {
        let prefix = tempdir()?;
        fs::create_dir(prefix.path().join("bin"))?;
        std::os::unix::fs::symlink(SH, prefix.path().join("bin/sh"))?;

        setup_usr_layout(prefix.path().to_str().unwrap(), None, Some(""))?;

        assert_eq!(
            fs::read_link(prefix.path().join("bin"))?,
            Path::new("usr/bin")
        );
        assert!(!prefix.path().join("usr/bin/sh").exists());
        assert!(!prefix.path().join(".bin.tmp").exists());
        Ok(())
    }
}
