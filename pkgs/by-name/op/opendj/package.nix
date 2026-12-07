{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  makeBinaryWrapper,
  pkg-config,
  alsa-lib,
  dbus,
  fontconfig,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  openssl,
  pipewire,
  sqlcipher,
  udev,
  vulkan-loader,
  wayland,
  zenity,
  nix-update-script,
}:
let
  runtimeLibs = [
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    vulkan-loader
    wayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opendj";
  version = "0.9.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "openwave-studio";
    repo = "opendj";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BuIMUOnpaBMRGFMC5dtH0ATTQMVPrzl5236H3QzVq0g=";
  };

  cargoHash = "sha256-UTk+ef+Q2+j1WPir6yCWPewgurNdTdj90rJNJ/ru4eA=";

  # Nested `cargo build` calls in tests inherit CARGO_BUILD_TARGET from
  # cargoCheckHook and write to <target>/<triple>/debug instead of <target>/debug.
  postPatch = ''
    substituteInPlace \
      crates/engine/src/plugins.rs \
      crates/studio-engine/src/engine.rs \
      crates/plugin-host/tests/clap.rs \
      crates/plugin-host/tests/vst3.rs \
      --replace-fail \
        'std::process::Command::new(cargo)' \
        'std::process::Command::new(cargo).env_remove("CARGO_BUILD_TARGET")'
  '';

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    alsa-lib
    dbus
    fontconfig
    libxkbcommon
    openssl
    pipewire
    sqlcipher
    udev
  ];

  cargoBuildFlags = [
    "-p"
    "opendj"
    "-p"
    "opendj-plugin-host"
    "-p"
    "opendj-studio"
  ];

  # Compiling the generated Slint UI requires about 30GB of RAM.
  requiredSystemFeatures = [ "big-parallel" ];

  cargoTestFlags = [
    "--workspace"
  ];

  postInstall = ''
    mkdir -p $out/share/opendj
    cp -R res/controllers $out/share/opendj/controllers

    install -Dm644 res/linux/70-opendj-hid-controllers.rules -t $out/lib/udev/rules.d
    install -Dm644 res/linux/app.opendj.openDJ.desktop -t $out/share/applications
    install -Dm644 res/linux/app.opendj.openDJ.png $out/share/icons/hicolor/512x512/apps/app.opendj.openDJ.png
    substitute res/linux/app.opendj.openDJ.metainfo.xml app.opendj.openDJ.metainfo.xml \
      --replace-fail "@VERSION@" "${finalAttrs.version}" \
      --replace-fail "@DATE@" "$(date -u -d "@$SOURCE_DATE_EPOCH" +%Y-%m-%d)"
    install -Dm644 app.opendj.openDJ.metainfo.xml -t $out/share/metainfo
  '';

  postFixup = ''
    for bin in opendj opendj-studio; do
      patchelf --add-rpath "${lib.makeLibraryPath runtimeLibs}" "$out/bin/$bin"
      wrapProgram "$out/bin/$bin" \
        --suffix PATH : "${lib.makeBinPath [ zenity ]}"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, modern, open-source DJ and mixing software built with Rust";
    homepage = "https://opendj.app";
    changelog = "https://github.com/openwave-studio/opendj/releases/tag/v${finalAttrs.src.rev}";
    # OpenDJ's source code is licensed as GPL-2.0-or-later, but built binaries link Slint,
    # which is GPL-3.0-only.
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ faukah ];
    mainProgram = "opendj";
    platforms = lib.platforms.linux;
  };
})
