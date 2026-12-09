{
  lib,
  python3Packages,
  fetchFromGitHub,
  desktop-file-utils,
  glib,
  gobject-introspection,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook4,
  bash,
  bindfs,
  android-tools,
  casilda,
  e2fsprogs,
  fakeroot,
  libadwaita,
  libgudev,
  libmanette,
  libxml2,
  unzip,
  vte-gtk4,
  wlroots_0_20,
  nix-update-script,
}:

let
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "waydroid-helper";
    repo = "waydroid-helper";
    tag = "v${version}";
    hash = "sha256-0R4Xs9oWvnmoS6/qn4HWGWpditDha7JefbO/6IllKUs=";
  };
in
python3Packages.buildPythonApplication {
  pname = "waydroid-helper";
  inherit version src;
  pyproject = false; # uses meson

  patches = [ ./use-system-libraries.patch ];

  postPatch = ''
    substituteInPlace dbus/meson.build \
      --replace-fail "dbus_dep.get_variable(pkgconfig: 'system_bus_services_dir')" "'$out/share/dbus-1/system-services'" \
      --replace-fail "dbus_dep.get_variable('datadir') / 'dbus-1' / 'system.d'" "'$out/share/dbus-1/system.d'"
    substituteInPlace systemd/meson.build \
      --replace-fail "systemd.get_variable(pkgconfig: 'systemdsystemunitdir')" "'$out/lib/systemd/system'" \
      --replace-fail "systemd.get_variable(pkgconfig: 'systemduserunitdir')" "'$out/lib/systemd/user'"
    substituteInPlace systemd/{system/waydroid-mount,user/waydroid-monitor}.service \
      --replace-fail "/usr/bin/waydroid-helper" "$out/bin/waydroid-helper"
  '';

  nativeBuildInputs = [
    desktop-file-utils
    glib
    gobject-introspection
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    bash
    casilda
    libadwaita
    libgudev
    libmanette
    libxml2
    vte-gtk4
    wlroots_0_20
  ];

  mesonFlags = [
    (lib.mesonEnable "embedded_window" true)
    (lib.mesonEnable "gamepad" true)
    (lib.mesonOption "dbus-policy-dir" "${placeholder "out"}/share/dbus-1/system.d")
    (lib.mesonOption "dbus-service-dir" "${placeholder "out"}/share/dbus-1/system-services")
    (lib.mesonOption "systemd-system-unit-dir" "${placeholder "out"}/lib/systemd/system")
    (lib.mesonOption "systemd-user-unit-dir" "${placeholder "out"}/lib/systemd/user")
  ];

  dependencies = with python3Packages; [
    aiofiles
    dbus-python
    httpx
    pycairo
    pygobject3
    pyyaml
    pywayland
  ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      "--prefix" "PATH" ":" "${
        lib.makeBinPath [
          android-tools
          bindfs
          e2fsprogs
          fakeroot
          unzip
        ]
      }"
    )
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/waydroid-helper/waydroid-helper/releases/tag/${src.tag}";
    description = "User-friendly way to configure Waydroid and install extensions, including Magisk and ARM translation";
    homepage = "https://github.com/waydroid-helper/waydroid-helper";
    license = lib.licenses.gpl3Plus;
    mainProgram = "waydroid-helper";
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
}
