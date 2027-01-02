use anyhow::bail;

use crate::systemd::unit_diff::cannot_be_restarted_directly;
use crate::systemd::unit_file::{parse_systemd_bool, UnitInfo};

#[derive(Debug, Clone, PartialEq)]
pub enum Action {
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

/// Action to take on a unit that migrated to NixOS ownership during the
/// post-activation pass. Honours the same X-* directives as
/// `handle_modified_unit`.
#[derive(Debug, PartialEq)]
pub enum MigrationAction {
    Skip,
    Reload,
    Restart,
    Start,
}

impl MigrationAction {
    /// Action to take on a migrated unit that is still active.
    pub fn for_active_unit(unit: &str, new_unit_info: &UnitInfo) -> Self {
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
    pub fn for_stopped_unit(new_unit_info: &UnitInfo) -> Self {
        if parse_systemd_bool(Some(new_unit_info), "Unit", "RefuseManualStart", false)
            || parse_systemd_bool(Some(new_unit_info), "Unit", "X-OnlyManualStart", false)
        {
            return Self::Skip;
        }

        Self::Start
    }
}

#[cfg(test)]
mod tests {

    use std::collections::HashMap;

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
