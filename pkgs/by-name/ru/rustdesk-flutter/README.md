# RustDesk on Wayland

`rustdesk-flutter` builds the Linux client with upstream's `drm` and `drm-wake`
features. **DRM capture is off by default.** Enable `allow-drm-capture` in
RustDesk settings or set `RUSTDESK_DRM_CAPTURE=Y` for the service. Display
wake defaults to on when using DRM capture.

Unattended access requires a configured root service running
`rustdesk --service`, access to the host's DRM devices, and the `uinput`
kernel module for remote input. Installing the package alone does not start
the service or configure authentication.

The service loads libdrmtap by its absolute Nix store path. Session processes
re-enter the wrapper after `sudo` strips library paths, so the service and
session use the same executable for RustDesk's IPC peer checks. The host
must provide working `sudo` or `su`.

## Updating

1. Check the source, Cargo hash and Dart lockfiles for the new RustDesk release.
2. Match the revision in [libdrmtap](../../li/libdrmtap/package.nix) to
   `LIBDRMTAP_SHA_PINNED` in RustDesk's `build.py`. Verify the library's ABI
   against `libs/scrap/src/common/drmtap_dl.rs`.
3. Check `reenter-wrapper.patch`, the DRM loader path and the `extended_text`
   substitution against the new source and lockfile.
4. Check whether upstream recognizes the `plasmalogin` Wayland greeter.
   Remove `plasmalogin.patch` once the greeter test passes without it.
5. Build the packages and run their checks from the repository root.

```sh
nix-build --no-out-link -A libdrmtap -A rustdesk-flutter \
  -A rustdesk-flutter.tests.version -A rustdesk-flutter.tests.greeter
```

The greeter test uses synthetic sessions to check login-screen detection and
DRM forwarding to a fresh greeter. With independent SSH or console access,
verify video, keyboard and pointer after logout, after a service restart at
the greeter, after login and at the lock screen.
