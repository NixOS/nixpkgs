{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  buildFHSEnv,
  pkg-config,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  cmake,
  perl,
  jq,
  uv,
  openssl,
  aws-lc,
  sqlite,
  zstd,
  zlib,
  glib,
  dbus,
  ffmpeg-headless,
  fontconfig,
  freetype,
  libxkbcommon,
  wayland,
  vulkan-loader,
  alsa-lib,
  libgit2,
  libxcb,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  nix-update-script,
}:

let
  runtimeLibs = lib.optionals stdenv.hostPlatform.isLinux [
    vulkan-loader
    wayland
    libxkbcommon
    fontconfig
    freetype
    libxcb
    libx11
    libxcursor
    libxi
    libxrandr
  ];

  bundleTarget =
    {
      x86_64-linux = "linux-x64";
      aarch64-darwin = "macos-arm64";
    }
    .${stdenv.hostPlatform.system};

  meta = {
    description = "Desktop app, agent, and manager to install, configure and run the Basalt local inference engine";
    homepage = "https://basaltllm.com";
    changelog = "https://github.com/jesdga95/basalt-desktop/releases/tag/v0.2.0";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      luvionis
    ];
    mainProgram = "basalt-desktop";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };

  unwrapped = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "basalt-desktop";
    version = "0.2.0";

    src = fetchFromGitHub {
      owner = "jesdga95";
      repo = "basalt-desktop";
      tag = "v${finalAttrs.version}";
      hash = "sha256-cIbyQVn29LcQy/GH0vRFUM9HROWGZumEpSwbCj+/lm8=";
    };

    cargoHash = "sha256-8lPYba0FoitZWQMC4dMEFLl9HgEeuYaCrcjbuV9Z3c8=";

    # `basalt-manager` and `basalt-agent` are built in `preBuild` and embedded into `basalt-desktop`.
    cargoBuildFlags = [
      "-p"
      "basalt-desktop"
    ];

    # UI tests require a display or network access.
    doCheck = false;

    nativeBuildInputs = [
      pkg-config
      cmake
      perl
      jq
      makeWrapper
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      copyDesktopItems
    ];

    buildInputs = [
      openssl
      aws-lc
      sqlite
      zstd
      zlib
      libgit2
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      glib
      dbus
      alsa-lib
    ]
    ++ runtimeLibs;

    env = {
      OPENSSL_NO_VENDOR = 1;
      ZSTD_SYS_USE_PKG_CONFIG = 1;
    };

    postPatch = ''
      substituteInPlace desktop/build.rs \
        --replace-fail \
          'let mut targets = vec!["linux-x64", "macos-arm64", "macos-x64"];' \
          'let mut targets = Vec::new();' \
        --replace-fail \
          'for t in ["windows-x64", "linux-arm64"] {' \
          'for t in ["linux-x64", "macos-arm64", "macos-x64", "windows-x64", "linux-arm64"] {'
    '';

    preBuild = ''
      cargo build --release --offline --locked \
        --target ${stdenv.hostPlatform.rust.rustcTarget} \
        -p basalt-manager -p basalt-agent

      mkdir -p desktop/bundle/${bundleTarget}
      cp target/${stdenv.hostPlatform.rust.rustcTarget}/release/basalt-manager desktop/bundle/${bundleTarget}/basalt-manager
      cp target/${stdenv.hostPlatform.rust.rustcTarget}/release/basalt-agent desktop/bundle/${bundleTarget}/basalt-agent

      jq -n \
        --arg mgrKey "${bundleTarget}/basalt-manager" \
        --arg mgr "$(sha256sum desktop/bundle/${bundleTarget}/basalt-manager | cut -d' ' -f1)" \
        --arg agtKey "${bundleTarget}/basalt-agent" \
        --arg agt "$(sha256sum desktop/bundle/${bundleTarget}/basalt-agent | cut -d' ' -f1)" \
        '{($mgrKey): $mgr, ($agtKey): $agt}' \
        > desktop/bundle/manifest.json
    '';

    postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
      rm -f "$out/bin/basalt-agent" "$out/bin/basalt-manager"
      wrapProgram "$out/bin/basalt-desktop" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "basalt-desktop";
        desktopName = "Basalt Desktop";
        comment = "Install, configure and run the Basalt local inference engine";
        exec = "basalt-desktop";
        icon = "basalt-desktop";
        categories = [
          "Utility"
          "Development"
        ];
        startupWMClass = "basalt-desktop";
      })
    ];

    passthru.updateScript = nix-update-script { };

    inherit meta;
  });
in
if stdenv.hostPlatform.isLinux then
  buildFHSEnv {
    pname = unwrapped.pname;
    version = unwrapped.version;

    # Provide an FHS runtime so the dynamically linked `basalt` engine downloaded
    # at runtime works on NixOS without requiring `programs.nix-ld`.
    targetPkgs =
      pkgs:
      [
        pkgs.stdenv.cc.cc.lib
        uv
        ffmpeg-headless
      ]
      ++ runtimeLibs;

    profile = ''
      export LD_LIBRARY_PATH="/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    '';

    runScript = "${unwrapped}/bin/basalt-desktop";

    extraInstallCommands = ''
      mkdir -p "$out/share"
      ln -s "${unwrapped}/share/applications" "$out/share/applications"
    '';

    passthru = {
      inherit unwrapped;
      updateScript = nix-update-script { };
    };

    inherit meta;
  }
else
  unwrapped
