{
  lib,
  fetchFromGitHub,
  rustPlatform,
  makeWrapper,
  pkg-config,
  cmake,
  lld,
  appstream,
  desktop-file-utils,
  dbus,
  alsa-lib,
  expat,
  fontconfig,
  freetype,
  glib,
  libGL,
  libheif,
  libxkbcommon,
  vulkan-loader,
  wayland,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  poppler-utils,
  _7zz,
}:

let
  runtimeLibraries = [
    alsa-lib
    expat
    fontconfig
    freetype
    libGL
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "marcel-rs";
  version = "0-unstable-2027-01-02";

  src = fetchFromGitHub {
    owner = "berker-z";
    repo = "marcel";
    rev = "02083bac25f8b384f60e9ccb78d631f4788ce04f";
    hash = "sha256-qrLCuFt6R+gwYYP3CfTfYHnN5ZCKlju7aqnkSgc4H3M=";
  };

  cargoHash = "sha256-XUB2vMxTRcs9Imbm20IB80OHRLj0bJYPsuHS5wTHI1I=";

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    makeWrapper
    pkg-config
    cmake
    lld
  ];

  buildInputs = runtimeLibraries ++ [ libheif ];
  nativeCheckInputs = [
    dbus
    _7zz
  ];

  preCheck = ''
    export HOME="$TMPDIR"
    export XDG_DATA_HOME="$TMPDIR/.local/share"
    export MARCEL_TEST_DBUS_SESSION_CONFIG="$PWD/packaging/test-session.conf"
    export MARCEL_TEST_REQUIRE_7ZZ=1
    export LD_LIBRARY_PATH=${lib.makeLibraryPath [ libheif ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    mkdir -p "$XDG_DATA_HOME/Trash/files" "$XDG_DATA_HOME/Trash/info"
  '';

  postInstall = ''
    make install-data PREFIX="$out" PORTAL=0 SEVENZIP=${lib.getExe' _7zz "7zz"}

    # Install the service templates for the opt-in NixOS integrations.
    install -Dm644 packaging/org.freedesktop.FileManager1.service \
      "$out/share/marcel/org.freedesktop.FileManager1.service"
    install -Dm644 packaging/org.freedesktop.impl.portal.desktop.marcel.service \
      "$out/share/marcel/org.freedesktop.impl.portal.desktop.marcel.service"
    install -Dm644 packaging/marcel.portal "$out/share/marcel/marcel.portal"

    wrapProgram "$out/bin/marcel-rs" \
      --prefix PATH : ${
        lib.makeBinPath [
          glib
          poppler-utils
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath (runtimeLibraries ++ [ libheif ])}
  '';

  nativeInstallCheckInputs = [
    appstream
    desktop-file-utils
  ];
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    appstreamcli validate --no-net --explain "$out/share/metainfo/io.github.berker_z.Marcel.metainfo.xml"
    desktop-file-validate "$out/share/applications/"*.desktop
    runHook postInstallCheck
  '';

  meta = {
    description = "Preview-first graphical file explorer";
    homepage = "https://github.com/berker-z/marcel";
    changelog = "https://github.com/berker-z/marcel/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    # The app is MIT, the bundled icons are GPL-3.0-or-later, and the fonts are OFL.
    license = with lib.licenses; [
      mit
      gpl3Plus
      ofl
    ];
    maintainers = with lib.maintainers; [ berker-z ];
    mainProgram = "marcel-rs";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
