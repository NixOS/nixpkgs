use serde::Deserialize;
use std::fs;
use std::path::{Path, PathBuf};

use anyhow::{Context, Result};

#[derive(Deserialize)]
pub struct Config {
    pub firmware: Option<String>,
    pub modprobe_binary: Option<String>,
    pub nix_store_mount_opts: Vec<String>,
    pub env_binary: Option<String>,
    pub sh_binary: Option<String>,
    pub etc_basedir: Option<String>,
    pub etc_metadata_image: Option<String>,
}

/// The part of `boot.json` that nixos-init reads.
///
/// Only the nixos-init extension is parsed. The bootspec of systems without a kernel (e.g.
/// containers) has no `kernel` field, which the `bootspec` crate requires.
#[derive(Deserialize)]
struct BootJson {
    #[serde(rename = "org.nixos.nixos-init.v1")]
    nixos_init: Config,
}

impl Config {
    /// Read the config from the bootspec in the toplevel directory.
    pub fn from_toplevel(toplevel: impl AsRef<Path>, prefix: &str) -> Result<Self> {
        let bootspec_path =
            PathBuf::from(prefix).join(toplevel.as_ref().join("boot.json").strip_prefix("/")?);

        let boot_json: BootJson = fs::read(bootspec_path)
            .context("Failed to read bootspec file")
            .and_then(|raw| serde_json::from_slice(&raw).context("Failed to read bootspec JSON"))?;

        Ok(boot_json.nixos_init)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    use indoc::indoc;
    use tempfile::tempdir;

    const TOPLEVEL: &str = "/nix/store/xxx-nixos-system";

    fn write_boot_json(prefix: &Path, content: &str) -> Result<()> {
        let dir = prefix.join(TOPLEVEL.strip_prefix('/').unwrap());
        fs::create_dir_all(&dir)?;
        fs::write(dir.join("boot.json"), content)?;
        Ok(())
    }

    /// Containers get a bootspec without kernel, kernelParams and initrd.
    #[test]
    fn kernelless_boot_json() -> Result<()> {
        let prefix = tempdir()?;
        write_boot_json(
            prefix.path(),
            indoc! {r#"
                {
                  "org.nixos.bootspec.v1": {
                    "init": "/nix/store/xxx-nixos-system/init",
                    "label": "NixOS 27.05 (Linux 6.18.67)",
                    "system": "x86_64-linux",
                    "toplevel": "/nix/store/xxx-nixos-system"
                  },
                  "org.nixos.nixos-init.v1": {
                    "env_binary": "/nix/store/xxx-coreutils/bin/env",
                    "nix_store_mount_opts": ["ro"],
                    "sh_binary": "/nix/store/xxx-bash/bin/sh"
                  },
                  "org.nixos.specialisation.v1": {}
                }
            "#},
        )?;

        let config = Config::from_toplevel(TOPLEVEL, prefix.path().to_str().unwrap())?;

        assert_eq!(config.nix_store_mount_opts, ["ro"]);
        assert_eq!(
            config.sh_binary.as_deref(),
            Some("/nix/store/xxx-bash/bin/sh")
        );
        assert_eq!(config.firmware, None);
        assert_eq!(config.modprobe_binary, None);
        Ok(())
    }

    #[test]
    fn missing_extension() -> Result<()> {
        let prefix = tempdir()?;
        write_boot_json(
            prefix.path(),
            r#"{"org.nixos.bootspec.v1": {"system": "x86_64-linux"}}"#,
        )?;

        let err = Config::from_toplevel(TOPLEVEL, prefix.path().to_str().unwrap())
            .err()
            .expect("config without the nixos-init extension must not load");

        assert!(
            format!("{err:#}").contains("org.nixos.nixos-init.v1"),
            "unexpected error: {err:#}"
        );
        Ok(())
    }
}
