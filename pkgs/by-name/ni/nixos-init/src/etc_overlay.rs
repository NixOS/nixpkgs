use std::{
    env, fs,
    os::{
        fd::{AsFd, AsRawFd, BorrowedFd, OwnedFd},
        unix::fs::PermissionsExt,
    },
    path::{Path, PathBuf},
};

use anyhow::{Context, Result, bail};
use rustix::{
    fs::{CWD, Mode, OFlags, mkdirat, openat, readlinkat},
    io::Errno,
    mount::{
        FsMountFlags, FsOpenFlags, MountAttrFlags, MoveMountFlags, OpenTreeFlags, UnmountFlags,
        fsconfig_create, fsconfig_set_fd, fsconfig_set_flag, fsconfig_set_string, fsmount, fsopen,
        move_mount, open_tree, unmount,
    },
};

use crate::{
    SYSROOT_PATH, config::Config, find_init_in_prefix, proc_mounts::Mounts, resolve_in_prefix,
    verify_init_is_nixos,
};

const OVERLAY_OPAQUE_XATTR: &str = "trusted.overlay.opaque";

pub struct EtcLayout {
    pub etc: String,
    pub metadata_image: String,
    pub basedir: String,
    pub rw: Option<RwLayout>,
}

/// The state of a mutable `/etc`, usually `/.rw-etc`.
pub struct RwLayout {
    pub root: PathBuf,
}

impl RwLayout {
    fn upper(&self) -> PathBuf {
        self.root.join("upper")
    }

    fn work(&self) -> PathBuf {
        self.root.join("work")
    }
}

/// Entrypoint for the `mount-etc-overlay` binary.
///
/// The activation script cannot reference its own toplevel, so it passes
/// the layout on the command line.
pub fn mount_etc_overlay() -> Result<()> {
    let args: Vec<String> = env::args().collect();

    let layout = match args.len() {
        3 | 4 => EtcLayout {
            etc: "/etc".to_string(),
            metadata_image: args[1].clone(),
            basedir: args[2].clone(),
            rw: args.get(3).map(|root| RwLayout {
                root: PathBuf::from(root),
            }),
        },
        _ => bail!("Usage: {} <metadata-image> <basedir> [<rw-state>]", args[0]),
    };

    setup_etc(&layout)
}

/// Entrypoint for the `initrd-etc-overlay` binary.
///
/// The layout comes from `init=` and bootspec so the initrd does not need
/// to be rebuilt per generation.
pub fn initrd_etc_overlay() -> Result<()> {
    let init_in_sysroot =
        find_init_in_prefix(SYSROOT_PATH).context("Failed to find init in sysroot")?;

    // A non-NixOS init= (e.g. init=/bin/sh) has no etc metadata image. Skip
    // mounting the overlay so initrd-init can switch root to the init directly.
    let Ok(toplevel) = verify_init_is_nixos(SYSROOT_PATH, &init_in_sysroot) else {
        log::info!(
            "{} is not a NixOS system, not setting up the etc overlay.",
            init_in_sysroot.display()
        );
        return Ok(());
    };

    let config = Config::from_toplevel(&toplevel, SYSROOT_PATH)?;

    let metadata_image = in_sysroot(
        config
            .etc_metadata_image
            .as_deref()
            .context("etc_metadata_image missing from bootspec")?,
    )?;
    let basedir = in_sysroot(
        config
            .etc_basedir
            .as_deref()
            .context("etc_basedir missing from bootspec")?,
    )?;

    setup_etc(&EtcLayout {
        etc: format!("{SYSROOT_PATH}/etc"),
        metadata_image,
        basedir,
        rw: config.etc_overlay_mutable.then(|| RwLayout {
            root: Path::new(SYSROOT_PATH).join(".rw-etc"),
        }),
    })
}

fn in_sysroot(path: &str) -> Result<String> {
    let resolved = resolve_in_prefix(SYSROOT_PATH, path)?;
    Ok(Path::new(SYSROOT_PATH)
        .join(resolved.strip_prefix("/")?)
        .to_str()
        .context("path is not UTF-8")?
        .to_owned())
}

pub fn setup_etc(layout: &EtcLayout) -> Result<()> {
    let mounts = Mounts::parse_from_proc_mounts()?;
    let mounted = mounts.find_mountpoint(&layout.etc);
    let live = mounted.is_some();

    let meta = build_metadata(&layout.metadata_image)?;

    if let Some(mounted) = mounted
        && mounted.mntopts.mentions("upperdir=") == layout.rw.is_some()
        && same_generation(meta.as_fd(), &layout.etc)
    {
        log::info!("{} is already up to date.", layout.etc);
        return Ok(());
    }

    log::info!("Setting up {} overlay...", layout.etc);

    if let Some(rw) = &layout.rw {
        // The mode of the upperdir becomes the mode of /etc.
        for dir in [rw.root.clone(), rw.upper(), rw.work()] {
            fs::create_dir_all(&dir)
                .with_context(|| format!("Failed to create {}", dir.display()))?;
            fs::set_permissions(&dir, fs::Permissions::from_mode(0o755))
                .with_context(|| format!("Failed to set the mode of {}", dir.display()))?;
        }
        remove_static_override(&rw.upper());
        clear_opaque_markers(&fd_path(&meta), &rw.upper())?;
    }

    let ovl = build_overlay(meta.as_fd(), layout)?;
    drop(meta);

    if live {
        transfer_submounts(&mounts, &layout.etc, ovl.as_fd(), layout.rw.is_some());

        let etc_fd = open_tree(CWD, &layout.etc, OpenTreeFlags::empty())
            .with_context(|| format!("Failed to open {}", layout.etc))?;
        move_mount(
            ovl.as_fd(),
            "",
            etc_fd.as_fd(),
            "",
            MoveMountFlags::MOVE_MOUNT_F_EMPTY_PATH
                | MoveMountFlags::MOVE_MOUNT_T_EMPTY_PATH
                | MoveMountFlags::MOVE_MOUNT_BENEATH,
        )
        .with_context(|| format!("Failed to move new overlay beneath {}", layout.etc))?;

        unmount(&layout.etc, UnmountFlags::DETACH)
            .with_context(|| format!("Failed to detach old {}", layout.etc))?;
    } else {
        fs::create_dir_all(&layout.etc)
            .with_context(|| format!("Failed to create {}", layout.etc))?;
        move_mount(
            ovl.as_fd(),
            "",
            CWD,
            &layout.etc,
            MoveMountFlags::MOVE_MOUNT_F_EMPTY_PATH,
        )
        .with_context(|| format!("Failed to attach overlay at {}", layout.etc))?;
    }

    Ok(())
}

/// Whether the mounted `etc` matches `meta`.
///
/// Both point `static` to the `etc` store path they were built from.
fn same_generation(meta: BorrowedFd<'_>, etc: &str) -> bool {
    let Ok(new) = readlinkat(meta, "static", Vec::new()) else {
        return false;
    };
    fs::read_link(format!("{etc}/static"))
        .is_ok_and(|mounted| mounted.as_os_str().as_encoded_bytes() == new.as_bytes())
}

/// Remove a user copy of the reserved `static` from the upperdir.
///
/// It would hide which generation is mounted.
fn remove_static_override(upper: &Path) {
    let path = upper.join("static");
    let Ok(meta) = fs::symlink_metadata(&path) else {
        return;
    };
    let removed = if meta.is_dir() {
        fs::remove_dir_all(&path)
    } else {
        fs::remove_file(&path)
    };
    match removed {
        Ok(()) => log::info!("Removed {} that shadowed /etc/static.", path.display()),
        Err(err) => log::warn!("Failed to remove {}: {err}.", path.display()),
    }
}

/// Clear stale opaque markers in the upperdir.
///
/// A directory created in the mutable `/etc` that does not exist in the
/// metadata layer is opaque in the upperdir. Once a later generation adds
/// entries below it, the marker hides them.
///
/// See <https://github.com/NixOS/nixpkgs/issues/505475>.
fn clear_opaque_markers(metadata: &Path, upper: &Path) -> Result<()> {
    let entries = fs::read_dir(metadata)
        .with_context(|| format!("Failed to read directory {}", metadata.display()))?;

    for entry in entries {
        let entry =
            entry.with_context(|| format!("Failed to read entry in {}", metadata.display()))?;
        if !entry
            .file_type()
            .with_context(|| format!("Failed to stat {}", entry.path().display()))?
            .is_dir()
        {
            continue;
        }

        let target = upper.join(entry.file_name());
        if fs::symlink_metadata(&target).is_ok_and(|m| m.is_dir()) {
            remove_opaque_xattr(&target);
            clear_opaque_markers(&entry.path(), &target)?;
        }
    }

    Ok(())
}

fn remove_opaque_xattr(path: &Path) {
    match xattr::get(path, OVERLAY_OPAQUE_XATTR) {
        Ok(None) => {}
        Ok(Some(_)) => match xattr::remove(path, OVERLAY_OPAQUE_XATTR) {
            Ok(()) => log::info!("Cleared stale opaque marker from {}.", path.display()),
            // Not fatal, at worst some managed entries stay hidden.
            Err(err) => log::warn!(
                "Failed to remove {OVERLAY_OPAQUE_XATTR} from {}: {err}.",
                path.display()
            ),
        },
        Err(err) => log::warn!(
            "Failed to read {OVERLAY_OPAQUE_XATTR} on {}: {err}.",
            path.display()
        ),
    }
}

fn build_metadata(image: &str) -> Result<OwnedFd> {
    let attrs = MountAttrFlags::MOUNT_ATTR_RDONLY
        | MountAttrFlags::MOUNT_ATTR_NODEV
        | MountAttrFlags::MOUNT_ATTR_NOSUID;

    match build_erofs(image, attrs) {
        Ok(mnt) => Ok(mnt),
        Err(Errno::NOTBLK) => {
            log::info!("File-backed erofs not available, falling back to a loop device.");
            let (loopdev, _guard) = attach_loop_device(image)?;
            build_erofs(&loopdev, attrs)
                .with_context(|| format!("Failed to mount erofs {image} via {loopdev}"))
        }
        Err(e) => Err(e).with_context(|| format!("Failed to mount erofs {image}")),
    }
}

fn build_erofs(source: &str, attrs: MountAttrFlags) -> rustix::io::Result<OwnedFd> {
    let fs = fsopen("erofs", FsOpenFlags::FSOPEN_CLOEXEC)?;
    fsconfig_set_string(fs.as_fd(), "source", source)?;
    // Set SB_RDONLY before get_tree so the block-device path opens RO.
    fsconfig_set_flag(fs.as_fd(), "ro")?;
    fsconfig_create(fs.as_fd())?;
    fsmount(fs.as_fd(), FsMountFlags::FSMOUNT_CLOEXEC, attrs)
}

fn build_overlay(meta: BorrowedFd<'_>, layout: &EtcLayout) -> Result<OwnedFd> {
    let fs = fsopen("overlay", FsOpenFlags::FSOPEN_CLOEXEC).context("fsopen overlay")?;

    fsconfig_set_fd(fs.as_fd(), "lowerdir+", meta).context("fsconfig lowerdir+")?;
    fsconfig_set_string(fs.as_fd(), "datadir+", &layout.basedir).context("fsconfig datadir+")?;
    fsconfig_set_string(fs.as_fd(), "redirect_dir", "on").context("fsconfig redirect_dir")?;
    fsconfig_set_string(fs.as_fd(), "metacopy", "on").context("fsconfig metacopy")?;
    if let Some(rw) = &layout.rw {
        // The old overlay keeps using the upperdir after a live switch, which
        // index=on refuses.
        fsconfig_set_string(fs.as_fd(), "index", "off").context("fsconfig index")?;
        fsconfig_set_string(fs.as_fd(), "upperdir", rw.upper()).context("fsconfig upperdir")?;
        fsconfig_set_string(fs.as_fd(), "workdir", rw.work()).context("fsconfig workdir")?;
    }
    fsconfig_create(fs.as_fd()).context("fsconfig create overlay")?;

    let mut attrs = MountAttrFlags::MOUNT_ATTR_NODEV
        | MountAttrFlags::MOUNT_ATTR_NOSUID
        | MountAttrFlags::MOUNT_ATTR_RELATIME;
    if layout.rw.is_none() {
        attrs |= MountAttrFlags::MOUNT_ATTR_RDONLY;
    }
    fsmount(fs.as_fd(), FsMountFlags::FSMOUNT_CLOEXEC, attrs).context("fsmount overlay")
}

fn fd_path(fd: &OwnedFd) -> PathBuf {
    PathBuf::from(format!("/proc/self/fd/{}", fd.as_raw_fd()))
}

/// Bind the submounts of the old `/etc` into the new overlay.
///
/// One that does not fit there must not keep the rest of `/etc` from being
/// updated.
fn transfer_submounts(mounts: &Mounts, etc: &str, ovl: BorrowedFd<'_>, mutable: bool) {
    for rel in mounts.outermost_below(etc) {
        let src = format!("{etc}/{rel}");
        if let Err(err) = transfer_submount(&src, rel, ovl, mutable) {
            log::warn!("Dropping submount {src}: {err:#}.");
        }
    }
}

fn transfer_submount(src: &str, rel: &str, ovl: BorrowedFd<'_>, mutable: bool) -> Result<()> {
    // With what is mounted inside. Attaching that separately would also
    // attach it to the old mount, which is a peer of its copy.
    let tree = open_tree(
        CWD,
        src,
        OpenTreeFlags::OPEN_TREE_CLONE
            | OpenTreeFlags::OPEN_TREE_CLOEXEC
            | OpenTreeFlags::AT_RECURSIVE,
    )
    .context("Failed to clone it")?;
    let target = resolve_mountpoint(ovl, rel, src, mutable)?
        .context("mountpoint to mount on does not exist in the new read-only /etc image")?;
    move_mount(
        tree.as_fd(),
        "",
        target.as_fd(),
        "",
        MoveMountFlags::MOVE_MOUNT_F_EMPTY_PATH | MoveMountFlags::MOVE_MOUNT_T_EMPTY_PATH,
    )
    .context("Failed to attach it to the new /etc")
}

/// Open or create the mountpoint for a submount inside the new overlay.
///
/// Uses `openat` rather than `openat2`, which systemd's `RestrictSUIDSGID=` blocks.
fn resolve_mountpoint(
    ovl: BorrowedFd<'_>,
    rel: &str,
    src: &str,
    create: bool,
) -> Result<Option<OwnedFd>> {
    let is_dir = fs::symlink_metadata(src).map_or(true, |m| m.is_dir());
    let mut cur = openat(ovl, c".", OFlags::PATH | OFlags::DIRECTORY, Mode::empty())
        .context("Failed to reopen overlay root")?;
    let mut it = rel.split('/').filter(|c| !c.is_empty()).peekable();

    while let Some(comp) = it.next() {
        let want_dir = it.peek().is_some() || is_dir;
        if create {
            if want_dir {
                let _ = mkdirat(cur.as_fd(), comp, Mode::from_raw_mode(0o755));
            } else {
                // Without O_EXCL, O_WRONLY copies an existing file up into the upperdir.
                let _ = openat(
                    cur.as_fd(),
                    comp,
                    OFlags::CREATE | OFlags::EXCL | OFlags::WRONLY | OFlags::NOFOLLOW,
                    Mode::from_raw_mode(0o644),
                );
            }
        }
        let mut flags = OFlags::PATH | OFlags::NOFOLLOW;
        if want_dir {
            flags |= OFlags::DIRECTORY;
        }
        cur = match openat(cur.as_fd(), comp, flags, Mode::empty()) {
            Ok(fd) => fd,
            Err(Errno::NOENT) if !create => return Ok(None),
            Err(e) => {
                return Err(e).with_context(|| format!("Failed to open {comp} in new /etc"));
            }
        };
    }
    Ok(Some(cur))
}

/// Attach `image` to a loop device that clears itself once unused.
fn attach_loop_device(image: &str) -> Result<(String, fs::File)> {
    let out = std::process::Command::new("losetup")
        .args(["--find", "--show", "--read-only", image])
        .output()
        .context("Failed to run losetup")?;
    if !out.status.success() {
        bail!(
            "losetup failed: {}",
            String::from_utf8_lossy(&out.stderr).trim()
        );
    }
    let path = String::from_utf8(out.stdout)?.trim().to_string();

    // Detaching a busy loop device only sets autoclear, so it goes away with
    // the erofs mount. The guard keeps it busy until then.
    let guard = fs::File::open(&path);
    let _ = std::process::Command::new("losetup")
        .args(["--detach", &path])
        .status();
    let guard = guard.with_context(|| format!("Failed to open loop device {path}"))?;

    Ok((path, guard))
}

#[cfg(test)]
mod tests {
    use super::*;

    use tempfile::tempdir;

    #[test]
    fn clears_opaque_only_for_matching_dirs() -> Result<()> {
        if !xattr::SUPPORTED_PLATFORM {
            return Ok(());
        }

        let metadata = tempdir()?;
        let upper = tempdir()?;

        fs::create_dir_all(metadata.path().join("nixos/sub"))?;
        fs::create_dir_all(upper.path().join("nixos/sub"))?;
        fs::create_dir_all(upper.path().join("only-upper"))?;

        // trusted.* xattrs need CAP_SYS_ADMIN, which the build sandbox lacks.
        if xattr::set(upper.path().join("nixos"), OVERLAY_OPAQUE_XATTR, b"y").is_err() {
            eprintln!("skipping: cannot set trusted.* xattrs in this environment");
            return Ok(());
        }
        xattr::set(upper.path().join("nixos/sub"), OVERLAY_OPAQUE_XATTR, b"y")?;
        xattr::set(upper.path().join("only-upper"), OVERLAY_OPAQUE_XATTR, b"y")?;

        clear_opaque_markers(metadata.path(), upper.path())?;

        assert!(xattr::get(upper.path().join("nixos"), OVERLAY_OPAQUE_XATTR)?.is_none());
        assert!(xattr::get(upper.path().join("nixos/sub"), OVERLAY_OPAQUE_XATTR)?.is_none());
        assert!(xattr::get(upper.path().join("only-upper"), OVERLAY_OPAQUE_XATTR)?.is_some());
        Ok(())
    }
}
