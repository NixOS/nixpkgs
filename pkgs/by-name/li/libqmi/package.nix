{
  lib,
  stdenv,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  gi-docgen,
  gobject-introspection,
  docbook-xsl-nons,
  docbook_xml_dtd_43,
  help2man,
  glib,
  python3,
  mesonEmulatorHook,
  libgudev,
  bash-completion,
  bashNonInteractive,
  libmbim,
  libqrtr-glib,
  buildPackages,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  withMan ? stdenv.buildPlatform.canExecute stdenv.hostPlatform,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libqmi";
  version = "1.38.0";

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "mobile-broadband";
    repo = "libqmi";
    tag = finalAttrs.version;
    hash = "sha256-bJbNfnKVJuhy/6EJgu5b7t6vxNTex/5heTzMzTzVREw=";
  };

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3
  ]
  ++ lib.optionals withMan [
    help2man
  ]
  ++ lib.optionals withIntrospection [
    gi-docgen
    gobject-introspection
    docbook-xsl-nons
    docbook_xml_dtd_43
  ]
  ++ lib.optionals (withIntrospection && !stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    mesonEmulatorHook
  ];

  buildInputs = [
    bash-completion
    bashNonInteractive # otherwise $out/bin/qmi-network has impure #!/bin/sh shebang.
    libmbim
  ]
  ++ lib.optionals withIntrospection [
    libgudev
  ];

  propagatedBuildInputs = [
    glib
  ]
  ++ lib.optionals withIntrospection [
    libqrtr-glib
  ];

  strictDeps = true;

  mesonFlags = [
    (lib.mesonOption "udevdir" "${placeholder "out"}/lib/udev")
    (lib.mesonBool "gtk_doc" withIntrospection)
    (lib.mesonBool "introspection" withIntrospection)
    (lib.mesonBool "man" withMan)
    (lib.mesonBool "qrtr" withIntrospection)
    (lib.mesonBool "udev" withIntrospection)
  ];

  doCheck = true;

  postPatch = ''
    patchShebangs \
      build-aux/qmi-codegen/qmi-codegen
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    homepage = "https://www.freedesktop.org/wiki/Software/libqmi/";
    description = "Modem protocol helper library";
    teams = [ lib.teams.freedesktop ];
    platforms = lib.platforms.linux;
    license = with lib.licenses; [
      # Library
      lgpl2Plus
      # Tools
      gpl2Plus
    ];
    changelog = "https://gitlab.freedesktop.org/mobile-broadband/libqmi/-/blob/${finalAttrs.version}/NEWS";
    pkgConfigModules = [ "qmi-glib" ];
  };
})
