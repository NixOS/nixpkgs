use std::path::{Path, PathBuf};

/// Scope of systemd unit management. System units live in /etc/systemd/system and
/// are managed via the system bus; user units live in /etc/systemd/user and are
/// managed via each logged-in user's session bus.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum UnitScope {
    System,
    User,
}

impl UnitScope {
    /// Path relative to a toplevel (or to /) where this scope's NixOS-managed
    /// unit files live.
    pub fn etc_dir(&self) -> &'static str {
        match self {
            UnitScope::System => "etc/systemd/system",
            UnitScope::User => "etc/systemd/user",
        }
    }

    /// Absolute path to the currently-active unit directory for this scope.
    pub fn current_dir(&self) -> &'static Path {
        Path::new(match self {
            UnitScope::System => "/etc/systemd/system",
            UnitScope::User => "/etc/systemd/user",
        })
    }

    /// Directory where unit action lists are persisted for
    /// resume-after-interrupt. The user scope uses XDG_RUNTIME_DIR so the
    /// unprivileged child can write to it.
    pub fn list_dir(&self) -> PathBuf {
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

    pub fn start_list_file(&self) -> PathBuf {
        self.list_dir().join("start-list")
    }
    pub fn restart_list_file(&self) -> PathBuf {
        self.list_dir().join("restart-list")
    }
    pub fn reload_list_file(&self) -> PathBuf {
        self.list_dir().join("reload-list")
    }
}
