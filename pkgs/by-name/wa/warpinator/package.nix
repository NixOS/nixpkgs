{
  stdenv,
  fetchFromGitHub,
  lib,
  gobject-introspection,
  meson,
  ninja,
  python3,
  gtk3,
  gdk-pixbuf,
  xapp,
  wrapGAppsHook3,
  gettext,
  polkit,
  glib,
  gitUpdater,
  bubblewrap,
  xapp-symbolic-icons,
}:

let
  pythonEnv = python3.withPackages (
    pp:
    with pp;
    [
      grpcio-tools
      protobuf
      pygobject3
      setproctitle
      python-xapp
      zeroconf
      grpcio
      cryptography
      pynacl
      netifaces
      netaddr
      ifaddr
      qrcode
    ]
    ++ qrcode.optional-dependencies.pil
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "warpinator";
  version = "2.0.10";

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "warpinator";
    rev = finalAttrs.version;
    hash = "sha256-4TW21nsvpPrQmoj84qGyPzv7LcoElkQQYIJNgK6vS4M=";
  };

  nativeBuildInputs = [
    meson
    ninja
    gobject-introspection
    wrapGAppsHook3
    gettext
    polkit # for its gettext
  ];

  buildInputs = [
    glib
    gtk3
    gdk-pixbuf
    pythonEnv
    xapp
  ];

  mesonFlags = [
    "-Dbundle-grpc=false"
    "-Dbundle-zeroconf=false"
  ];

  postPatch = ''
    chmod +x install-scripts/*
    patchShebangs .

    find . -type f -exec sed -i \
      -e s,/usr/libexec/warpinator,$out/libexec/warpinator,g \
      {} +

    # We make bubblewrap mode always available since
    # landlock mode is not supported in old kernels.
    substituteInPlace src/warpinator-launch.py \
      --replace-fail '"/usr/bin/python3"' '"${pythonEnv.interpreter}"' \
      --replace-fail "/usr/bin/bwrap" "${bubblewrap}/bin/bwrap" \
      --replace-fail 'GLib.find_program_in_path("bwrap")' "True"

    substituteInPlace data/warpinator-send-check \
      --replace-fail "gdbus call" "${glib}/bin/gdbus call"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ xapp-symbolic-icons ]}"
    )
  '';

  passthru.updateScript = gitUpdater {
    ignoredVersions = "^master.*";
  };

  meta = {
    homepage = "https://github.com/linuxmint/warpinator";
    description = "Share files across the LAN";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
