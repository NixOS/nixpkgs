{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchpatch,
  replaceVars,
  nix-update-script,
  callPackage,
  pkg-config,
  autoAddDriverRunpath,
  alsa-lib,
  android-tools,
  brotli,
  bzip2,
  celt,
  ffmpeg-alvr ? callPackage ./ffmpeg.nix { },
  gmp,
  jack2,
  lame,
  libx11,
  libxi,
  libxrandr,
  libxcursor,
  libdrm,
  libglvnd,
  libogg,
  libpng,
  libtheora,
  libunwind,
  libva,
  libvdpau,
  libxkbcommon,
  openapv,
  openssl,
  openvr,
  pipewire,
  rust-cbindgen,
  soxr,
  vulkan-headers,
  vulkan-loader,
  wayland,
  x264,
  xvidcore,
  zstd,
}:
let
  bindgenClang22Patch = fetchpatch {
    url = "https://github.com/rust-lang/rust-bindgen/commit/2426dd68cd12e0ac022bca18efb9c7d0acd27e12.patch";
    includes = [ "bindgen/clang.rs" ];
    hash = "sha256-PGESxnE2UrnQT8byYxU83+FlghsZJMUz4aOpCuEG+IE=";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alvr";

  version = "20.14.1";

  src = fetchFromGitHub {
    owner = "alvr-org";
    repo = "ALVR";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true; # TODO devendor openvr
    hash = "sha256-9fckUhUPAbcmbqOdUO8RlwuK8/nf1fc7XQBrAu5YaR4=";
  };

  cargoHash = "sha256-OTCMWrlwnfpUhm6ssOE133e/3DaQFnOU+NunN2c1N+g=";

  patches = [
    (replaceVars ./fix-finding-libs.patch {
      ffmpeg = lib.getDev ffmpeg-alvr;
      x264 = lib.getDev x264;
    })
    (fetchpatch {
      url = "https://github.com/alvr-org/ALVR/commit/12a238b9ac9d63438163ff82cbd689733558a1e4.patch";
      hash = "sha256-yvIGjopXIwGXajs5/RlAo+eqfVNnXlomKy/VO/dL+gc=";
    })
  ];

  postPatch = ''
    # Fix build with rust ≥1.100, fixed in ashpd 0.8.2
    substituteInPlace $cargoDepsCopy/*/ashpd-0.8.1/src/desktop/clipboard.rs \
      --replace-fail 'self.0.call("SetSelection"' 'self.0.call::<()>("SetSelection"'

    # Fix bindgen <0.72.1 with clang ≥22
    for dir in $cargoDepsCopy/*/bindgen-*; do
      patch -p2 -d "$dir" < ${bindgenClang22Patch}
    done

    # Cargo ≥1.100 nests the build directories one level deeper
    substituteInPlace alvr/filesystem/src/lib.rs \
      --replace-fail 'Path::new(env!("OUT_DIR"))' 'Path::new(env!("OUT_DIR")).parent().unwrap()'
    substituteInPlace alvr/vrcompositor_wrapper/build.rs \
      --replace-fail '../../..' '../../../..'
  '';

  env = {
    NIX_CFLAGS_COMPILE = toString [
      "-lbrotlicommon"
      "-lbrotlidec"
      "-lcrypto"
      "-lpng"
      "-lssl"
    ];
    RUSTFLAGS = toString (
      map (a: "-C link-arg=${a}") [
        "-Wl,--push-state,--no-as-needed"
        "-lEGL"
        "-lwayland-client"
        "-lxkbcommon"
        "-Wl,--pop-state"
      ]
    );
  };

  cargoBuildFlags = [
    "--exclude=alvr_xtask"
    "--workspace"
  ];

  nativeBuildInputs = [
    rust-cbindgen
    pkg-config
    rustPlatform.bindgenHook
    autoAddDriverRunpath
  ];

  buildInputs = [
    alsa-lib
    android-tools
    brotli
    bzip2
    celt
    ffmpeg-alvr
    gmp
    jack2
    lame
    libx11
    libxcursor
    libxi
    libxrandr
    libdrm
    libglvnd
    libogg
    libpng
    libtheora
    libunwind
    libva
    libvdpau
    libxkbcommon
    openapv
    openssl
    openvr
    pipewire
    soxr
    vulkan-headers
    vulkan-loader
    wayland
    x264
    xvidcore
    zstd
  ];

  postBuild = ''
    # Build SteamVR driver ("streamer")
    cargo xtask build-streamer --release
  '';

  postInstall = ''
    install -Dm755 ${finalAttrs.src}/alvr/xtask/resources/alvr.desktop $out/share/applications/alvr.desktop
    install -Dm644 ${finalAttrs.src}/resources/ALVR-Icon.svg $out/share/icons/hicolor/scalable/apps/alvr.svg

    # Install SteamVR driver
    mkdir -p $out/{libexec,lib/alvr,share}
    cp -r ./build/alvr_streamer_linux/lib64/. $out/lib
    cp -r ./build/alvr_streamer_linux/libexec/. $out/libexec
    cp -r ./build/alvr_streamer_linux/share/. $out/share
    ln -s $out/lib $out/lib64
  '';

  passthru = {
    inherit ffmpeg-alvr;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Stream VR games from your PC to your headset via Wi-Fi";
    homepage = "https://github.com/alvr-org/ALVR/";
    changelog = "https://github.com/alvr-org/ALVR/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "alvr_dashboard";
    maintainers = with lib.maintainers; [
      luNeder
      jopejoe1
      eyjhb
    ];
    platforms = lib.platforms.linux;
  };
})
