"""Run the pinned Linux server launch and login checks with a synthetic seat0."""

import subprocess
import sys
import tempfile
from pathlib import Path


def item(source, signature):
    """Extract a Rust item through its closing brace at the same indentation."""
    start = source.index(signature)
    indent = signature[: len(signature) - len(signature.lstrip())]
    end = source.index("\n" + indent + "}", start)
    return source[start : end + len(indent) + 2]


source = Path(sys.argv[1])
base = (source / "libs/base/src/platform/linux.rs").read_text()
linux = (source / "src/platform/linux.rs").read_text()
harness = r"""
use std::env;
use desktop::Desktop;
const DISPLAY_SERVER_WAYLAND: &str = "wayland";
const LOGIND_SESSION_ARG: &str = "--logind-session=";
mod desktop {
    use super::DISPLAY_SERVER_WAYLAND;
    #[derive(Default)]
    DESKTOP
    impl Desktop {
        METHODS
    }
}
FUNCTIONS

// Synthetic logind session, with no TTY or compositor probing.
fn get_values_of_seat0_with_gdm_wayland(indices: &[usize]) -> Vec<String> {
    line_values(indices, &format!("c1 900 {} seat0", env::args().nth(1).unwrap()))
}
fn get_display_server_of_session(_: &str) -> String { env::args().nth(2).unwrap() }
fn is_wayland_tty_greeter(_: &str, _: &str) -> bool { false }

mod base { pub mod config { pub mod keys {
    pub const OPTION_ALLOW_DRM_CAPTURE: &str = "allow-drm-capture";
}}}
struct Config;
impl Config {
    fn get_bool_option(key: &str) -> bool {
        assert_eq!(key, "allow-drm-capture");
        env::var_os("SERVICE_DRM").is_some()
    }
}

// Capture the actual --server environment instead of spawning a child.
type Child = Vec<(&'static str, String)>;
type ResultType<T> = Result<T, ()>;
fn get_cur_term(_: &str) -> Option<String> { None }
fn suggest_best_term() -> String { "xterm".into() }
fn run_me(_: Vec<&str>) -> ResultType<Child> { panic!("unexpected root launch") }
fn run_as_user(args: Vec<&str>, user: Option<(String, String)>, envs: Child)
    -> ResultType<Option<Child>>
{
    assert_eq!(args, ["--server"]);
    assert_eq!(user.unwrap(), ("900".into(), env::args().nth(1).unwrap()));
    Ok(Some(envs))
}

fn main() {
    let args: Vec<_> = env::args().collect();
    let mut desktop = Desktop::default();
    desktop.username = args[1].clone();
    desktop.protocol = args[2].clone();
    desktop.uid = "900".into();
    let login: bool = args[3].parse().unwrap();
    let capture: bool = args[4].parse().unwrap();
    let child = try_start_server_(Some(&desktop)).unwrap().unwrap();
    assert_eq!(desktop.is_login_wayland(), login, "service classification: {args:?}");
    // A fresh account has no synced option. Only the forwarded setting can enable DRM.
    env::remove_var("SERVICE_DRM");
    for (key, value) in child { env::set_var(key, value); }
    assert_eq!(drm_capture_enabled(), capture, "fresh server: {args:?}");
    assert_eq!(is_login_screen_wayland(), login, "login screen: {args:?}");
}
"""
methods = "\n".join(
    item(linux, "        " + signature)
    for signature in (
        "pub fn is_wayland(",
        "pub fn is_login_wayland(",
        "pub(super) fn root_server_session(",
        "pub(super) fn uses_service_environment(",
    )
)
functions = [
    item(base, "pub fn is_gdm_user("),
    item(base, "fn line_values("),
    next(
        line
        for line in linux.splitlines()
        if line.startswith("pub(crate) const ENV_DRM_CAPTURE:")
    ),
    item(linux, "pub fn drm_capture_enabled("),
    item(linux, "pub fn is_login_screen_wayland("),
    item(linux, "fn append_audio_latency_envs("),
    item(linux, "fn try_start_server_("),
]
with tempfile.TemporaryDirectory() as scratch:
    program = Path(scratch) / "greeter.rs"
    program.write_text(
        harness.replace("DESKTOP", item(linux, "    pub struct Desktop {"))
        .replace("METHODS", methods)
        .replace("FUNCTIONS", "\n".join(functions))
    )
    executable = program.with_suffix("")
    subprocess.run(
        [
            "rustc",
            "--edition=2021",
            "--cfg",
            'feature="drm"',
            program,
            "-o",
            executable,
        ],
        check=True,
    )
    # account, session type, service DRM opt-in, login screen, fresh child DRM
    for account, protocol, enabled, login, capture in [
        ("plasmalogin", "wayland", True, "true", "true"),
        ("sddm", "wayland", True, "true", "true"),
        ("desktop", "wayland", True, "false", "false"),
        ("plasmalogin", "wayland", False, "true", "false"),
        ("plasmalogin", "x11", True, "false", "false"),
    ]:
        subprocess.run(
            [executable, account, protocol, login, capture],
            env={"SERVICE_DRM": "Y"} if enabled else {},
            check=True,
        )
