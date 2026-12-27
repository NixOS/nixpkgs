use std::cell::RefCell;
use std::collections::HashMap;
use std::rc::Rc;
use std::time::Duration;

use anyhow::{Context, Result};
use dbus::blocking::stdintf::org_freedesktop_dbus::Properties;
use dbus::blocking::{LocalConnection, Proxy};

use super::systemd_manager::OrgFreedesktopSystemd1Manager;

// Reuse the same default timeout that systemd uses. See https://github.com/systemd/systemd/blob/8b4278d12ec55cc3f96764bc8197e1055fbb6d3f/src/libsystemd/sd-bus/bus-internal.h#L312
pub const BUS_TIMEOUT: Duration = Duration::from_secs(25);

// Reuse the same daemon reload/reexecute timeout that systemd uses. See https://github.com/systemd/systemd/blob/5366dbdbd44ba4dc0c914dd4daa1a5297e0b2bde/src/basic/constants.h#L18
pub const DAEMON_RELOAD_TIMEOUT: Duration = Duration::from_secs(180);

// Used during times of waiting for D-Bus to process messages.
pub const DBUS_PROCESS_TIME: Duration = Duration::from_millis(500);

pub struct UnitState<'a, 'b> {
    pub state: String,
    pub substate: String,
    pub proxy: Proxy<'a, &'b LocalConnection>,
}

// Asks the currently running systemd instance via dbus which units are active. Returns a hash
// where the key is the name of each unit and the value a hash of load, state, substate.
pub fn get_active_units<'a, 'b>(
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

pub fn unit_is_active(conn: &LocalConnection, unit: &str) -> Result<bool> {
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

#[derive(Debug)]
pub enum Job {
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

pub fn systemd1_proxy(conn: &LocalConnection) -> Proxy<'_, &LocalConnection> {
    conn.with_proxy(
        "org.freedesktop.systemd1",
        "/org/freedesktop/systemd1",
        BUS_TIMEOUT,
    )
}

pub fn login1_proxy(conn: &LocalConnection) -> Proxy<'_, &LocalConnection> {
    conn.with_proxy(
        "org.freedesktop.login1",
        "/org/freedesktop/login1",
        BUS_TIMEOUT,
    )
}

pub fn block_on_jobs(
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
