{
  lib,
  rustPlatform,
  bashInteractive,
  cacert,
  buildFHSEnv,
  cargo-tauri,
  coreutils,
  dpkg,
  fetchFromGitHub,
  fetchNpmDeps,
  nix-update-script,
  glib-networking,
  gst_all_1,
  libayatana-appindicator,
  nodejs_24,
  npmHooks,
  openssl,
  pkg-config,
  webkitgtk_4_1,
  wrapGAppsHook4,
  zsh,
  aws-lc,
}:

let
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.1.926-beta";
=======
<<<<<<< HEAD
  version = "0.1.926-beta";
=======
  version = "0.1.933-beta";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.1.933-beta";
=======
  version = "0.1.926-beta";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  unsloth-desktop-unwrapped = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "unsloth-desktop-unwrapped";
    inherit version;

    src = fetchFromGitHub {
      owner = "unslothai";
      repo = "unsloth";
      tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-ogow3FEmpT3XYJ3sr8+CaYV5JSSu282g94NPKN70Lxc=";
=======
<<<<<<< HEAD
      hash = "sha256-ogow3FEmpT3XYJ3sr8+CaYV5JSSu282g94NPKN70Lxc=";
=======
      hash = "sha256-ipSm1pO/hSJ1FtLbvba7cg2oCh1ca23osqWVLCSmv4w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-ipSm1pO/hSJ1FtLbvba7cg2oCh1ca23osqWVLCSmv4w=";
=======
      hash = "sha256-ogow3FEmpT3XYJ3sr8+CaYV5JSSu282g94NPKN70Lxc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    cargoRoot = "studio/src-tauri";
    buildAndTestSubdir = finalAttrs.cargoRoot;
<<<<<<< HEAD
<<<<<<< HEAD
    cargoHash = "sha256-0G1XDtSTvVNDrOAITnnH2u4IEakrJpKnv/SIBPr8JWc=";
=======
<<<<<<< HEAD
    cargoHash = "sha256-0G1XDtSTvVNDrOAITnnH2u4IEakrJpKnv/SIBPr8JWc=";
=======
    cargoHash = "sha256-qC83oYU0LZuNaCvEnqL+g+lz/ZhWRhn3rmFYidyVs8A=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    cargoHash = "sha256-qC83oYU0LZuNaCvEnqL+g+lz/ZhWRhn3rmFYidyVs8A=";
=======
    cargoHash = "sha256-0G1XDtSTvVNDrOAITnnH2u4IEakrJpKnv/SIBPr8JWc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    npmRoot = "studio/frontend";
    npmDeps = fetchNpmDeps {
      name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
      inherit (finalAttrs) src;
      sourceRoot = "${finalAttrs.src.name}/${finalAttrs.npmRoot}";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-X3rn47RhnT79HsPs+3F4KCod16/zWM8rIOpF7sAaIyM=";
=======
<<<<<<< HEAD
      hash = "sha256-X3rn47RhnT79HsPs+3F4KCod16/zWM8rIOpF7sAaIyM=";
=======
      hash = "sha256-if/lxGbYglDZZFG35A41Zb7tF3pTXi/LWrWlcnyxuZI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-if/lxGbYglDZZFG35A41Zb7tF3pTXi/LWrWlcnyxuZI=";
=======
      hash = "sha256-X3rn47RhnT79HsPs+3F4KCod16/zWM8rIOpF7sAaIyM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    cargoBuildFlags = [
      "--config"
      "profile.release.strip=true"
    ];

    nativeBuildInputs = [
      cargo-tauri.hook
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
      nodejs_24
      npmHooks.npmConfigHook
      pkg-config
      wrapGAppsHook4
    ];

    buildInputs = [
      aws-lc
      glib-networking
      libayatana-appindicator
      openssl
      webkitgtk_4_1
    ];

    nativeCheckInputs = [
      bashInteractive
      cacert
      dpkg
      zsh
    ];

    # Tests changing the process-wide PATH interfere with other tests' children.
    dontUseCargoParallelTests = true;

    postPatch = ''
      substituteInPlace studio/src-tauri/tauri.conf.json \
        --replace-fail '"createUpdaterArtifacts": true' '"createUpdaterArtifacts": false'

      # The environment isolation tests invoke env with a custom PATH.
      substituteInPlace studio/src-tauri/src/process.rs \
        --replace-fail '"/usr/bin/env"' '"${lib.getExe' coreutils "env"}"'

      # The Debian updater tests expect package management tools in /usr/bin.
      substituteInPlace studio/src-tauri/src/debian_update.rs \
        --replace-fail '/usr/bin/dpkg-query' '${lib.getExe' dpkg "dpkg-query"}' \
        --replace-fail 'system_command("/usr/bin/dpkg")' 'system_command("${lib.getExe dpkg}")'

      # Exercise the history preservation tests with shells and env from the store.
      substituteInPlace studio/src-tauri/src/shell_path.rs \
        --replace-fail '["/bin", "/usr/bin", "/usr/local/bin", "/opt/homebrew/bin"]' \
          '["${lib.getBin bashInteractive}/bin", "${lib.getBin zsh}/bin"]' \
        --replace-fail '.env("PATH", "/usr/bin:/bin")' '.env("PATH", "${lib.getBin coreutils}/bin")'
    '';

    preBuild = ''
      # Upstream stamps the release version into these placeholders in CI.
      # This cannot be in postPatch or else cargoSetupPostPatchHook complains
      # about inconsistency between Cargo.lock and its vendored version.
      substituteInPlace studio/src-tauri/Cargo.toml studio/src-tauri/Cargo.lock \
        --replace-fail 'version = "2026.4.8"' 'version = "${finalAttrs.version}"'
    '';

    meta = {
      description = "Desktop application for running and training AI models locally (unwrapped)";
      homepage = "https://unsloth.ai/";
      license = lib.licenses.agpl3Only;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
      ];
    };
  });
in
buildFHSEnv {
  pname = "unsloth-desktop";
  inherit version;
  __structuredAttrs = true;

  includeClosures = true;

  targetPkgs =
    pkgs: with pkgs; [
      webkitgtk_4_1
      gtk3
      libsoup_3
      glib-networking
      gsettings-desktop-schemas
      hicolor-icon-theme
      shared-mime-info
      libayatana-appindicator
      libnghttp2
      nodejs_24
      cacert
      gcc
      pciutils
      vulkan-loader
    ];

  profile = ''
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
    export GIO_EXTRA_MODULES="${glib-networking}/lib/gio/modules:$GIO_EXTRA_MODULES"
    export WEBKIT_DISABLE_DMABUF_RENDERER=1
    export CC=gcc
  '';

  runScript = "${unsloth-desktop-unwrapped}/bin/unsloth-studio";

  extraInstallCommands = ''
    install -Dm644 ${unsloth-desktop-unwrapped}/share/applications/Unsloth.desktop \
      $out/share/applications/unsloth-desktop.desktop
    substituteInPlace $out/share/applications/unsloth-desktop.desktop \
      --replace-fail "Exec=unsloth-studio" "Exec=unsloth-desktop"
    install -Dm644 ${unsloth-desktop-unwrapped}/share/icons/hicolor/128x128/apps/unsloth-studio.png \
      $out/share/icons/hicolor/128x128/apps/unsloth-studio.png
  '';

  passthru = {
    inherit unsloth-desktop-unwrapped;
    updateScript = nix-update-script {
      attrPath = "unsloth-desktop.unsloth-desktop-unwrapped";
      extraArgs = [ "--version=unstable" ];
    };
  };

  meta = {
    description = "Desktop application for running and training AI models locally";
    homepage = "https://unsloth.ai/";
    changelog = "https://github.com/unslothai/unsloth/releases";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ parry-97 ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "unsloth-desktop";
    longDescription = ''
      Builds Unsloth Desktop from source and wraps it in an FHS environment.

      The app manages its own runtime in ~/.unsloth/studio: on first run it
      bootstraps a uv venv, installs the unsloth PyPI backend and PyTorch
      (CUDA wheels selected by GPU), and downloads prebuilt llama.cpp binaries.
      These runtime components are not part of this package.

      Note: the in-app self-updater cannot replace the read-only store binary;
      update by rebuilding this package.
    '';
  };
}
