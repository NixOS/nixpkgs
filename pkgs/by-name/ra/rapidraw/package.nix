{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchNpmDeps,
  fetchurl,
  rustPlatform,
  makeWrapper,
  pkg-config,
  wrapGAppsHook4,
  openssl,
  onnxruntime,
  webkitgtk_4_1,
  aws-lc,
  oniguruma,
  gtk3,
  glib,
  gdk-pixbuf,
  libappindicator,
  cairo,
  pango,
  libxrender,
  libxrandr,
  libxi,
  libxfixes,
  libxext,
  libxcursor,
  libx11,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  libjpeg,
  libpng,
  zlib,
  libGL,
  dbus,
  gvfs,
  libheif,
  libgphoto2,
  ffmpeg_9,
  glib-networking,
  nodejs_24,
  npmHooks,
  cargo-tauri,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

let
  arch = stdenv.hostPlatform.parsed.cpu.name;
  # Use upstreams pre-build webgpu plugin, since it is not packaged in nixpkgs yet (requires packaging Dawn first)
  webgpuPlugin = fetchurl {
    url = "https://huggingface.co/CyberTimon/RapidRAW-Models/resolve/fd3a8ffa6e67a693832eb728dfa5e4f5f27af3e8/onnxruntimes-v1.24.4/libonnxruntime-providers-webgpu-linux-${arch}.so";
    hash =
      {
        x86_64 = "sha256-W3Ebnc7OzC0I/7M9OEffTH0kgEwtH/k6om0tEYkcmRY=";
        aarch64 = "sha256-+IMJTmgvOFF3zB/1NgBRZtGN6oZH2us9SuDQMPD85lk=";
      }
      .${arch};
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rapidraw";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.7.2";
=======
<<<<<<< HEAD
  version = "1.7.2";
=======
  version = "1.7.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.7.3";
=======
  version = "1.7.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "CyberTimon";
    repo = "RapidRAW";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-mKxYpq8Z+DFyLt8TQtyRhJScDZgRxoUZBSELYaoXHSg=";
=======
<<<<<<< HEAD
    hash = "sha256-mKxYpq8Z+DFyLt8TQtyRhJScDZgRxoUZBSELYaoXHSg=";
=======
    hash = "sha256-pbnXF6aCZlHL1EG7OtHMxA2uu7lD3t9Xe/meaBU/9B4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-pbnXF6aCZlHL1EG7OtHMxA2uu7lD3t9Xe/meaBU/9B4=";
=======
    hash = "sha256-mKxYpq8Z+DFyLt8TQtyRhJScDZgRxoUZBSELYaoXHSg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoHash = "sha256-JRq7IdNsrL+vpVP23Q/ONDFgBVm4T+79+DbW/OaVYB8=";

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    hash = "sha256-MbecY5iU1Swc1gCPsIaiiOJ2/BZx7j5+qSW9tH5tyKs=";
  };

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    wrapGAppsHook4
    nodejs_24
    npmHooks.npmConfigHook
    cargo-tauri.hook
    rustPlatform.bindgenHook
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    aws-lc
    oniguruma
    nodejs_24
    glib-networking
    openssl
    gtk3
    glib
    gdk-pixbuf
    cairo
    pango
    libx11
    libxi
    libxcursor
    libxext
    libxrandr
    libxrender
    libxcb
    libxfixes
    libxkbcommon
    vulkan-loader
    libjpeg
    libpng
    zlib
    libGL
    dbus
    libheif
    onnxruntime
    wrapGAppsHook4
    libgphoto2
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    webkitgtk_4_1
    libappindicator
    gvfs
  ];

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";

  # Set HOME for npm to avoid permission issues and add node_modules to path
  preBuild = ''
    export PATH="$PWD/node_modules/.bin:$PATH"

    # Configure Tauri to use lowercase binary name
    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail '  "identifier": "io.github.CyberTimon.RapidRAW",' '  "identifier": "io.github.CyberTimon.RapidRAW", "mainBinaryName": "rapidraw",'

    # Patch out required runtime dependencies to avoid downloading them during the build
    # onnxruntime is correctly linked during postInstall
    substituteInPlace src-tauri/build.rs \
      --replace-fail 'runtime_libraries(&target_os, &target_arch)' 'Vec::<(&str, &str, &str)>::new()' \
      --replace-fail 'ensure_ffmpeg(&target_os, &target_arch, &dest_dir);' ' '
  '';

  tauriBuildFlags = [
    "--no-sign"
    "--features"
    "tethering"
  ];

  dontWrapGApps = true;

  env = {
    ORT_STRATEGY = "system";
  };

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      # Patch the .desktop file to set the Categories field
      sed -i '/^Categories=/c\Categories=Graphics;Photography' "$out/share/applications/RapidRAW.desktop"

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      install -Dm644 data/io.github.CyberTimon.RapidRAW.metainfo.xml -t $out/share/metainfo

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      install -Dm644 data/io.github.CyberTimon.RapidRAW.metainfo.xml -t $out/share/metainfo

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      # Ensure the resources directory exists before linking
      mkdir -p $out/lib/RapidRAW/resources

      # Link onnxruntime shared library
      ln -sf ${onnxruntime}/lib/libonnxruntime.so $out/lib/RapidRAW/resources/libonnxruntime.so
      # Install vendored webgpu plugin
      install -Dm755 ${webgpuPlugin} $out/lib/RapidRAW/resources/libonnxruntime_providers_webgpu.so
      patchelf --set-rpath ${lib.makeLibraryPath [ stdenv.cc.cc.lib ]} \
        $out/lib/RapidRAW/resources/libonnxruntime_providers_webgpu.so
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # The app also dlopen()s libonnxruntime.dylib at a hardcoded path inside the bundle
      mkdir -p "$out/Applications/RapidRAW.app/Contents/Resources/resources"
      ln -sf ${onnxruntime}/lib/libonnxruntime.dylib "$out/Applications/RapidRAW.app/Contents/Resources/resources/libonnxruntime.dylib"
    '';

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapGApp $out/bin/rapidraw \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.buildInputs} \
        --set ORT_STRATEGY "system" \
        --set RAPIDRAW_FFMPEG_DIR "${lib.getLib ffmpeg_9}/lib"
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      wrapGApp "$out/Applications/RapidRAW.app/Contents/MacOS/rapidraw" \
        --set ORT_STRATEGY "system" \
        --set RAPIDRAW_FFMPEG_DIR "${lib.getLib ffmpeg_9}/lib"
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Blazingly-fast, non-destructive, and GPU-accelerated RAW image editor built with performance in mind";
    homepage = "https://github.com/CyberTimon/RapidRAW";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # WebGPU plugin for linux
    ];
    mainProgram = "rapidraw";
    maintainers = with lib.maintainers; [
      philipdb
      taciturnaxolotl
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
