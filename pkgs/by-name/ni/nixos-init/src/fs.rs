use std::{fs, path::Path};

use anyhow::{Context, Result, anyhow};
use rustix::mount::MountFlags;

/// Convert mount options into the per-mount flags for a bind remount.
///
/// Also returns the unsupported options. The kernel ignores filesystem options and superblock flags
/// (e.g. `sync`) in a bind remount.
pub fn bind_mount_flags(opts: &[String]) -> (MountFlags, Vec<&str>) {
    let mut flags = MountFlags::empty();
    let mut unsupported = Vec::new();
    for opt in opts {
        match opt.as_str() {
            "ro" => flags |= MountFlags::RDONLY,
            "rw" => flags.remove(MountFlags::RDONLY),
            "nosuid" => flags |= MountFlags::NOSUID,
            "suid" => flags.remove(MountFlags::NOSUID),
            "nodev" => flags |= MountFlags::NODEV,
            "dev" => flags.remove(MountFlags::NODEV),
            "noexec" => flags |= MountFlags::NOEXEC,
            "exec" => flags.remove(MountFlags::NOEXEC),
            "nosymfollow" => flags |= MountFlags::NOSYMFOLLOW,
            "noatime" => flags |= MountFlags::NOATIME,
            "nodiratime" => flags |= MountFlags::NODIRATIME,
            "relatime" => flags |= MountFlags::RELATIME,
            "strictatime" => flags |= MountFlags::STRICTATIME,
            other => unsupported.push(other),
        }
    }
    (flags, unsupported)
}

/// Atomically symlink a file.
///
/// This will first symlink the original to a temporary path with a `.tmp` suffix and then move the
/// symlink to its actual path.
/// The temporary and actual paths are located in the same directory, which is created if it does
/// not exist.
pub fn atomic_symlink(original: impl AsRef<Path>, link: impl AsRef<Path>) -> Result<()> {
    let mut i = 0;

    let tmp_path = loop {
        let parent = link
            .as_ref()
            .parent()
            .ok_or(anyhow!("Failed to determine parent of {:?}", link.as_ref()))?;
        if !parent.exists() {
            std::fs::create_dir(parent)?;
        }

        let mut tmp_path = link.as_ref().as_os_str().to_os_string();
        tmp_path.push(format!(".tmp{i}"));

        let res = std::os::unix::fs::symlink(&original, &tmp_path);
        match res {
            Ok(()) => break tmp_path,
            Err(err) => {
                if err.kind() != std::io::ErrorKind::AlreadyExists {
                    return Err(err).context(format!(
                        "Failed to symlink to temporary file {}",
                        tmp_path.display()
                    ));
                }
            }
        }
        i += 1;
    };

    fs::rename(&tmp_path, &link).with_context(|| {
        format!(
            "Failed to rename {} to {}",
            tmp_path.display(),
            link.as_ref().display()
        )
    })?;

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bind_mount_flags_reports_unsupported_options() {
        let opts = ["ro", "nosuid", "nosymfollow", "sync", "compress=zstd"].map(String::from);

        let (flags, unsupported) = bind_mount_flags(&opts);

        assert_eq!(
            flags,
            MountFlags::RDONLY | MountFlags::NOSUID | MountFlags::NOSYMFOLLOW
        );
        assert_eq!(unsupported, ["sync", "compress=zstd"]);
    }

    #[test]
    fn bind_mount_flags_last_option_wins() {
        let opts = ["ro", "noexec", "rw", "exec"].map(String::from);

        assert_eq!(bind_mount_flags(&opts), (MountFlags::empty(), vec![]));
    }
}
