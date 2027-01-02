import time
from datetime import timedelta

ZOOM_LOG = "/tmp/zoom-us.log"
ZOOM_PID = "/tmp/zoom-us.pid"
ZOOM_WINDOW = "Zoom Workplace"
ZOOM_COMMAND = f"zoom > {ZOOM_LOG} 2>&1 & echo $! > {ZOOM_PID}"
ZOOM_FHSENV = "@zoomFhsenv@"


def zoom_failure(message):
    return Exception(f"{message}:\n" + machine.execute(f"cat {ZOOM_LOG}")[1])


def zoom_running():
    return machine.execute(f"kill -0 $(cat {ZOOM_PID})")[0] == 0


def wait_for_zoom_window(find_window, timeout=120):
    deadline = time.monotonic() + timeout
    while (window := find_window()) is None:
        # Fail fast, e.g. on a missing library, instead of waiting out the timeout.
        if not zoom_running():
            raise zoom_failure("zoom exited before opening its main window")
        if time.monotonic() > deadline:
            raise zoom_failure(f"timed out waiting for the {ZOOM_WINDOW} window")
        time.sleep(1)
    return window


def check_zoom_stays_up(find_window):
    # Catch crashes shortly after startup.
    machine.sleep(duration=timedelta(seconds=20))
    if find_window() is None:
        raise zoom_failure(f"the {ZOOM_WINDOW} window disappeared shortly after startup")


def stop_zoom():
    # Anchored so that it doesn't match this shell.
    machine.succeed("pkill -f '^/opt/zoom/' || true")
    machine.wait_until_fails(f"kill -0 $(cat {ZOOM_PID})")


def check_fhsenv(present=(), absent=()):
    for path in present:
        machine.succeed(f"test -e {ZOOM_FHSENV}/{path}")
    for path in absent:
        machine.fail(f"test -e {ZOOM_FHSENV}/{path}")
