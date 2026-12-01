{
  lib,
  stdenv,
  stdenvNoCC,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  unzip,
  pkg-config,
  cmake,
  python3,
  shaderc,
  vulkan-headers,
  vulkan-loader,
  spirv-headers,
  openblas,
  alsa-lib,
  alsa-plugins,
  pipewire,
  libva,
  ffmpeg-headless,
  openssl,
  libxkbcommon,
  wayland,
  fontconfig,
  freetype,
  curl,
  wl-clipboard,
  wtype,
  makeWrapper,
  makeBinaryWrapper,
  autoAddDriverRunpath,
  symlinkJoin,
  util-linux,
  libx11,
  libxcb,
  libxcursor,
  libxrandr,
  libxi,
  writeShellScript,
  nix,
  common-updater-scripts,
  nix-update-script,
  _experimental-update-script-combinators,
}:

let
  pname = "anomaly-hex";
  version = "3.9.1";

  alsaPlugins = symlinkJoin {
    name = "anomaly-hex-alsa-plugins";
    paths = [
      "${pipewire}/lib/alsa-lib"
      "${alsa-plugins}/lib/alsa-lib"
    ];
  };

  # nix-update builds src for the system it evaluates, and a Darwin fetchurl
  # derivation cannot be built on a Linux builder. Prefetch the zip here and
  # write its hash in directly.
  updateScript = _experimental-update-script-combinators.sequence [
    (nix-update-script {
      extraArgs = [
        "--system"
        "x86_64-linux"
      ];
    })
    (writeShellScript "update-anomaly-hex-darwin" ''
      set -euo pipefail
      export PATH=${
        lib.makeBinPath [
          nix
          common-updater-scripts
        ]
      }:$PATH
      attr="''${UPDATE_NIX_ATTR_PATH:-anomaly-hex}"
      version=$(nix-instantiate --system x86_64-linux --eval --strict -A "$attr.version" | tr -d '"')
      hash=$(nix-hash --to-sri --type sha256 "$(nix-prefetch-url "https://github.com/anomalyco/hex/releases/download/v$version/hex-$version-macos-arm64.zip")")
      update-source-version "$attr" "$version" "$hash" --system=aarch64-darwin --ignore-same-version
    '')
  ];

  meta = {
    description = "Local-first voice dictation";
    homepage = "https://anoma.ly/hex/";
    changelog = "https://github.com/anomalyco/hex/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      MarkusZoppelt
      kaynetik
    ];
    mainProgram = "hex";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };

  # Darwin repackages the notarized release zip: build.rs needs xcode-select
  # and Apple Swift frameworks that are unavailable in the sandbox
  darwin = stdenvNoCC.mkDerivation {
    inherit pname version;

    __structuredAttrs = true;

    src = fetchurl {
      url = "https://github.com/anomalyco/hex/releases/download/v${version}/hex-${version}-macos-arm64.zip";
      hash = "sha256-X/EhwUOHENhYMJBMzwxxALYHrL3KBychZuYjX/JQ4nc=";
    };

    nativeBuildInputs = [
      unzip
      makeBinaryWrapper
    ];

    sourceRoot = ".";

    dontBuild = true;

    # Rewriting Mach-O files would invalidate the code signature
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/Applications $out/bin
      cp -R Hex.app $out/Applications/Hex.app
      makeBinaryWrapper $out/Applications/Hex.app/Contents/MacOS/hex $out/bin/hex

      runHook postInstall
    '';

    passthru = { inherit updateScript; };

    meta = meta // {
      description = "Local-first voice dictation (prebuilt macOS app)";
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };

  linux = rustPlatform.buildRustPackage {
    inherit pname version;

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "anomalyco";
      repo = "hex";
      tag = "v${version}";
      hash = "sha256-/ft91arVLUUlNCcN6pXO+CSjQE9Va6NkVre3MqVfjww=";
    };

    cargoHash = "sha256-G86V+27QEFF0TYk8Lh0DcH95N8fd8hueXxyzYeWppRI=";

    nativeBuildInputs = [
      pkg-config
      cmake
      python3
      shaderc
      makeWrapper
      autoAddDriverRunpath
    ];

    buildInputs = [
      vulkan-headers
      vulkan-loader
      spirv-headers
      openblas
      alsa-lib
      openssl
      libxkbcommon
      wayland
      fontconfig
      freetype
      libx11
      libxcb
      libxcursor
      libxrandr
      libxi
    ];

    # The OpenCode tests use curl; the adoption test runs the Linux installer, which needs flock
    nativeCheckInputs = [
      curl
      util-linux
    ];

    dontUseCmakeConfigure = true;

    # The test suite shares process-global state, so we run it one test at a time.
    dontUseCargoParallelTests = true;

    # Rune crates read files from sibling crates of a rune checkout: rune-text
    # embeds fonts from ../../../rune/assets and rune-paint's build script reads
    # shaders from ../rune-render. In the vendored tree these crates are named
    # <crate>-<version>, so add unversioned symlinks next to them.
    postPatch = ''
      for dir in "$cargoDepsCopy"/source-git-*/{rune,rune-render}-0.0.1; do
        ln -sfn "$(basename "$dir")" "''${dir%-0.0.1}"
      done
    '';

    env = {
      OPENSSL_NO_VENDOR = "1";
      BLA_VENDOR = "OpenBLAS";
    };

    # Desktop and installed-model tests are #[ignore]d upstream
    preCheck = ''
      export HOME="$TMPDIR/hex-test-home"
      mkdir -p "$HOME"
    '';

    postInstall = ''
      install -Dm644 packaging/anomaly.hex.desktop $out/share/applications/anomaly.hex.desktop
      substituteInPlace $out/share/applications/anomaly.hex.desktop \
        --replace-fail '@HEX_BIN@' "$out/bin/hex"
      mkdir -p $out/share/icons
      cp -R packaging/linux/icons/hicolor $out/share/icons/hicolor
    '';

    # Vulkan, OpenBLAS, ALSA, Wayland, PipeWire and VA-API are loaded at runtime
    postFixup = ''
      wrapProgram $out/bin/hex \
        --prefix PATH : ${
          lib.makeBinPath [
            curl
            wl-clipboard
            wtype
            ffmpeg-headless
          ]
        } \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            vulkan-loader
            openblas
            alsa-lib
            wayland
            libxkbcommon
            fontconfig
            # Loaded with dlopen by the X11 window and its XWayland overlay
            libxcb
            libx11
            libxcursor
            libxi
            pipewire
            libva
          ]
        } \
        --set ALSA_PLUGIN_DIR ${alsaPlugins}
    '';

    passthru = { inherit updateScript; };

    inherit meta;
  };
in
if stdenv.hostPlatform.isDarwin then darwin else linux
