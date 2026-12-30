{
  lib,
  fetchFromGitHub,
  addDriverRunpath,
  alsa-lib,
  callPackage,
  cmake,
  dbus,
  ffmpeg-headless,
  fontconfig,
  gtk3,
  libGL,
  libayatana-appindicator,
  libde265,
  libdecor,
  libdrm,
  libgbm,
  libopus,
  libpulseaudio,
  libusb1,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  libxtst,
  makeBinaryWrapper,
  nasm,
  nixosTests,
  pipewire,
  pkg-config,
  pulseaudio,
  rustPlatform,
  systemdLibs,
  util-linux,
  versionCheckHook,
  vulkan-loader,
  wayland,
  wayland-scanner,
  wl-clipboard,
  writableTmpDirAsHomeHook,
  xdg-utils,
}:

let
  # loaded at runtime by the vendored SDL and nightjar
  dlopenLibs = [
    alsa-lib
    dbus
    gtk3
    libGL
    libayatana-appindicator
    libdecor
    libdrm
    libgbm
    libpulseaudio
    libx11
    libxcursor
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxscrnsaver
    libxtst
    pipewire
    systemdLibs
    vulkan-loader
    wayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nightjar";
  version = "8.1.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "RamazanKara";
    repo = "nightjar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b33PA9Mz23y7aG5T2QPVkEb5MgZPjtko3AkwJO0ewAQ=";
    # patched SDL, can't use sdl3 from nixpkgs
    fetchSubmodules = true;
  };

  # autostart must launch the wrapper
  # usbip must match the running kernel
  postPatch = ''
    grep -qx 'pyrowave_commit=${finalAttrs.passthru.pyrowave.src.rev}' protocol/desktop-media/pyrowave-sdk.pin

    substituteInPlace protocol/desktop-{media,usb}/Cargo.toml \
      --replace-fail 'rusb = { version = "0.9", features = ["vendored"] }' 'rusb = "0.9"'

    substituteInPlace protocol/desktop/src/autostart.rs \
      --replace-fail 'let current = std::env::current_exe().ok();' \
        "let current = Some(PathBuf::from(\"$out/bin/nightjar\"));"

    substituteInPlace protocol/desktop-media/src/usb_linux.rs \
      --replace-fail '[&str; 4] = [' '[&str; 5] = ["/run/current-system/sw/bin", '

    substituteInPlace protocol/desktop-media/src/usb_linux/tests.rs \
      --replace-fail ':/usr/bin:/bin"' ":$PATH\""

    substituteInPlace protocol/desktop-media/src/usb_linux.rs protocol/desktop/packaging/linux/usb/* \
      --replace-fail /usr/lib/nightjar $out/lib/nightjar

    substituteInPlace protocol/desktop-media/src/usb_linux.rs protocol/desktop/packaging/linux/usb/nightjar-usb-helper \
      --replace-fail /usr/lib/udev $out/lib/udev \
      --replace-fail /usr/share/polkit-1 $out/share/polkit-1
  '';

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    nasm
    pkg-config
    rustPlatform.bindgenHook
    wayland-scanner
  ];

  buildInputs = [
    ffmpeg-headless
    libde265
    libopus
    libusb1
  ]
  ++ dlopenLibs;

  cargoHash = "sha256-/jvuEymnDXSYe9g1KZTjNynw/Jd1MtoDrOYZueg6j5M=";

  nativeCheckInputs = [
    util-linux
    writableTmpDirAsHomeHook
  ];

  # expects /usr paths
  checkFlags = [
    "--skip"
    "usb_linux::tests::what_the_install_creates_is_not_writable_by_others"
    "--skip"
    "stream::direct_motion::input_thread::tests::no_event_is_lost_or_overtaken_across_many_presents"
  ];

  postInstall = ''
    mkdir -p $out/lib/nightjar
    mv $out/bin/nightjar $out/lib/nightjar/nightjar
    ln -s ${finalAttrs.passthru.pyrowave}/lib/libpyrowave-shared.so $out/lib/nightjar/

    pushd protocol/desktop/packaging
    install -Dm644 linux/io.github.ramazankara.nightjar.desktop -t $out/share/applications
    install -Dm644 linux/io.github.ramazankara.nightjar.metainfo.xml -t $out/share/metainfo
    for icon in icons/[0-9]*.png; do
      size=$(basename $icon .png)
      install -Dm644 $icon $out/share/icons/hicolor/''${size}x$size/apps/io.github.ramazankara.nightjar.png
    done
    install -Dm644 linux/udev/*.rules linux/usb/*.rules -t $out/lib/udev/rules.d
    install -Dm644 linux/usb/*.policy -t $out/share/polkit-1/actions
    install -Dm755 linux/usb/nightjar-usb-helper -t $out/lib/nightjar
    popd

    substituteInPlace $out/lib/nightjar/nightjar-usb-helper \
      --replace-fail 'PATH=/usr/sbin:' 'PATH=/run/current-system/sw/bin:/usr/sbin:'
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postFixup = ''
    patchelf $out/lib/nightjar/nightjar --add-rpath ${lib.makeLibraryPath dlopenLibs}:${addDriverRunpath.driverLink}/lib
    makeWrapper $out/lib/nightjar/nightjar $out/bin/nightjar --suffix PATH : ${
      lib.makeBinPath [
        fontconfig
        pulseaudio
        wl-clipboard
        xdg-utils
      ]
    }
  '';

  buildAndTestSubdir = "protocol";

  cargoBuildFlags = [ "--package=nightjar-desktop" ];

  cargoRoot = "protocol";

  cargoTestFlags = [
    "--package"
    "nightjar-desktop"
    "--package"
    "nightjar-desktop-config"
    "--package"
    "nightjar-desktop-media"
    "--package"
    "nightjar-desktop-ui"
    "--package"
    "nightjar-desktop-usb"
  ];

  # same profile as upstream CI
  checkType = "debug";
  dontUseCmakeConfigure = true;
  useNextest = true;

  passthru = {
    pyrowave = callPackage ./pyrowave.nix { nightjar-src = finalAttrs.src; };
    tests = { inherit (nixosTests) nightjar; };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Low-latency game streaming client for Moonlight-compatible hosts";
    homepage = "https://rubylight.de/nightjar/";
    changelog = "https://github.com/RamazanKara/nightjar/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
    mainProgram = "nightjar";
  };
})
