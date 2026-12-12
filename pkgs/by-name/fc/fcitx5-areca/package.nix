{
  lib,
  stdenv,
  cmake,
  dbus,
  fcitx5,
  fetchFromGitHub,
  gdk-pixbuf,
  go,
  gobject-introspection,
  gtk4,
  libei,
  libinput,
  libportal,
  ninja,
  nix-update-script,
  pkg-config,
  python3,
  udev,
  wayland,
  wayland-scanner,
  wrapGAppsHook4,
}:
let
  pythonEnv = python3.withPackages (ps: [ ps.pygobject3 ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fcitx5-areca";
  version = "8.3.29";

  src = fetchFromGitHub {
    owner = "xhkzeroone";
    repo = "ArecaIME";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tvXfcCsJ1cdQIVs9OkMbl69F47nETcla+qxFIMusW7E=";
    fetchSubmodules = true;
  };

  strictDeps = true;

  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace data/areca-settings-launcher.in \
      --replace-fail "exec python3" "exec ${lib.getExe pythonEnv}"
  '';

  nativeBuildInputs = [
    cmake
    go
    gobject-introspection
    ninja
    pkg-config
    wayland-scanner
    wrapGAppsHook4
  ];

  buildInputs = [
    dbus
    fcitx5
    gdk-pixbuf
    gtk4
    libei
    libinput
    libportal
    udev
    wayland
  ];

  preConfigure = ''
    export GOCACHE=$TMPDIR/go-cache
    export GOPATH=$TMPDIR/go
    export GOPROXY=off
  '';

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
  ];

  dontWrapGApps = true;

  postFixup = ''
    wrapGApp $out/bin/areca-settings --prefix PATH : ${lib.makeBinPath [ fcitx5 ]}
  '';

  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Vietnamese input method addon for Fcitx5";
    homepage = "https://github.com/xhkzeroone/ArecaIME";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ justanoobcoder ];
    platforms = lib.platforms.linux;
  };
})
