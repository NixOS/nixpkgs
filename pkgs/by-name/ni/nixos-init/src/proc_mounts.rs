use std::{fs, path::Path};

use anyhow::{Context, Result};

pub struct Mounts {
    inner: Vec<Mount>,
}

#[derive(Debug)]
pub struct Mount {
    _spec: String,
    pub file: String,
    _vfstype: String,
    pub mntopts: MntOpts,
}

#[derive(Debug)]
pub struct MntOpts {
    inner: Vec<String>,
}

impl Mounts {
    pub fn parse_from_proc_mounts() -> Result<Self> {
        // Anyone can mount something with a path that is not UTF-8.
        let proc_mounts = fs::read("/proc/mounts").context("Failed to read /proc/mounts")?;
        Self::parse(&String::from_utf8_lossy(&proc_mounts))
    }

    fn parse(s: &str) -> Result<Self> {
        let mut inner = Vec::new();
        for line in s.lines() {
            // The first field can be empty.
            let mut split = line.split(' ');
            let mount = Mount {
                _spec: unescape(split.next().context("Failed to parse spec")?),
                file: unescape(split.next().context("Failed to parse file")?),
                _vfstype: split.next().context("Failed to parse vfstype")?.to_string(),
                mntopts: MntOpts::parse(split.next().context("Failed to parse mntopts")?),
            };
            inner.push(mount);
        }
        Ok(Self { inner })
    }

    pub fn find_mountpoint(&self, mountpoint: &str) -> Option<&Mount> {
        self.inner.iter().rev().find(|m| m.file == mountpoint)
    }

    /// The outermost mountpoints below `path`, relative to it.
    pub fn outermost_below(&self, path: &str) -> Vec<&str> {
        let mut below: Vec<&Path> = self
            .inner
            .iter()
            .filter_map(|m| Path::new(&m.file).strip_prefix(path).ok())
            .filter(|rel| !rel.as_os_str().is_empty())
            .collect();
        // Compares components, so a path comes before what is below it.
        below.sort();
        let mut outermost: Vec<&Path> = Vec::new();
        for rel in below {
            if !outermost.last().is_some_and(|last| rel.starts_with(last)) {
                outermost.push(rel);
            }
        }
        outermost.iter().filter_map(|rel| rel.to_str()).collect()
    }
}

/// Undo the escaping of ` `, `\t`, `\n`, `#` and `\` in `/proc/mounts`
/// (`mangle()` in `fs/proc_namespace.c`).
fn unescape(field: &str) -> String {
    field
        .replace("\\040", " ")
        .replace("\\011", "\t")
        .replace("\\012", "\n")
        .replace("\\043", "#")
        .replace("\\134", "\\")
}

impl MntOpts {
    fn parse(s: &str) -> Self {
        let mut vec = Vec::new();
        for sp in s.split(',') {
            vec.push(sp.to_string());
        }

        Self { inner: vec }
    }

    pub fn contains(&self, s: &str) -> bool {
        self.inner.contains(&s.to_string())
    }

    pub fn mentions(&self, s: &str) -> bool {
        self.inner.iter().any(|o| o.contains(s))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    use indoc::indoc;

    #[test]
    fn test_proc_mounts_parsing() -> Result<()> {
        let s = indoc! {r"
            /dev/mapper/root / btrfs rw,noatime,compress=zstd:3,ssd,discard=async,space_cache=v2,subvolid=5,subvol=/ 0 0
            tmpfs /run tmpfs rw,nosuid,nodev,size=15350916k,nr_inodes=819200,mode=755 0 0
            devtmpfs /dev devtmpfs rw,nosuid,size=3070184k,nr_inodes=7671201,mode=755 0 0
            devpts /dev/pts devpts rw,nosuid,noexec,relatime,gid=3,mode=620,ptmxmode=666 0 0
            tmpfs /dev/shm tmpfs rw,nosuid,nodev 0 0
            proc /proc proc rw,nosuid,nodev,noexec,relatime 0 0
            ramfs /run/keys ramfs rw,nosuid,nodev,relatime,mode=750 0 0
            sysfs /sys sysfs rw,nosuid,nodev,noexec,relatime 0 0
            /dev/mapper/root /nix/store btrfs ro,nosuid,nodev,noatime,compress=zstd:3,ssd,discard=async,space_cache=v2,subvolid=5,subvol=/ 0 0
            securityfs /sys/kernel/security securityfs rw,nosuid,nodev,noexec,relatime 0 0
            cgroup2 /sys/fs/cgroup cgroup2 rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot 0 0
            none /sys/fs/pstore pstore rw,nosuid,nodev,noexec,relatime 0 0
            efivarfs /sys/firmware/efi/efivars efivarfs rw,nosuid,nodev,noexec,relatime 0 0
            bpf /sys/fs/bpf bpf rw,nosuid,nodev,noexec,relatime,mode=700 0 0
            hugetlbfs /dev/hugepages hugetlbfs rw,nosuid,nodev,relatime,pagesize=2M 0 0
            mqueue /dev/mqueue mqueue rw,nosuid,nodev,noexec,relatime 0 0
            debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
            tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
        "};

        let mounts = Mounts::parse(s)?;
        if let Some(nix_store_mount) = mounts.find_mountpoint("/nix/store") {
            println!("{nix_store_mount:?}");
            println!("{:?}", nix_store_mount.mntopts);
            assert!(nix_store_mount.mntopts.contains("ro"));
            assert!(!nix_store_mount.mntopts.contains("no"));
        }

        Ok(())
    }

    #[test]
    fn finds_outermost_mountpoints() -> Result<()> {
        let mounts = Mounts::parse(indoc! {r"
            overlay /etc overlay ro 0 0
            tmpfs /etc/nested/a tmpfs rw 0 0
            tmpfs /etc/nested tmpfs rw 0 0
            tmpfs /etc/nested-too tmpfs rw 0 0
            tmpfs /etc/nested/a/b tmpfs rw 0 0
            tmpfs /etc/with\040space tmpfs rw 0 0
            tmpfs /etc/nested tmpfs rw 0 0
            tmpfs /etcetera/x tmpfs rw 0 0
        "})?;
        assert_eq!(
            mounts.outermost_below("/etc"),
            ["nested", "nested-too", "with space"]
        );
        Ok(())
    }

    #[test]
    fn parses_mounts_without_source() -> Result<()> {
        let mounts = Mounts::parse(" /etc/mnt tmpfs rw 0 0\n")?;
        assert!(mounts.find_mountpoint("/etc/mnt").is_some());
        Ok(())
    }

    #[test]
    fn unescapes_whitespace_in_paths() -> Result<()> {
        let mounts =
            Mounts::parse("tmpfs /etc/a\\040b\\011c\\012d\\043e\\134f\\134040 tmpfs rw 0 0\n")?;
        assert!(mounts.find_mountpoint("/etc/a b\tc\nd#e\\f\\040").is_some());
        Ok(())
    }
}
