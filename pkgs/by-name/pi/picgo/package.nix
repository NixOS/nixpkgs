{
  lib,
  stdenv,
  fetchFromGitHub,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  electron_43,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "picgo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.0.5";
=======
<<<<<<< HEAD
  version = "3.0.5";
=======
  version = "3.1.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.1.0";
=======
  version = "3.0.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Molunerfinn";
    repo = "PicGo";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-8n3Xg6ddFBeBPBfpAHMp7NmuV62utHRf9DLU53d0VE4=";
=======
<<<<<<< HEAD
    hash = "sha256-8n3Xg6ddFBeBPBfpAHMp7NmuV62utHRf9DLU53d0VE4=";
=======
    hash = "sha256-faZlxy8rzvDPREJ/8LTlJ+dNn4klPiP9k3v8ZWyn33g=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-faZlxy8rzvDPREJ/8LTlJ+dNn4klPiP9k3v8ZWyn33g=";
=======
    hash = "sha256-8n3Xg6ddFBeBPBfpAHMp7NmuV62utHRf9DLU53d0VE4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Lh4Goa7zeV53UqvA2a4hrrnHaJ2LxWt+G7+K/YsMDdo=";
=======
<<<<<<< HEAD
    hash = "sha256-Lh4Goa7zeV53UqvA2a4hrrnHaJ2LxWt+G7+K/YsMDdo=";
=======
    hash = "sha256-oatxhcNf5z9KS3u6ep/CW+xFszY50xtlKdykc383Fzg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-oatxhcNf5z9KS3u6ep/CW+xFszY50xtlKdykc383Fzg=";
=======
    hash = "sha256-Lh4Goa7zeV53UqvA2a4hrrnHaJ2LxWt+G7+K/YsMDdo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetcherVersion = 5;
  };

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
    makeWrapper
    copyDesktopItems
  ];

  buildPhase = ''
    runHook preBuild

    pnpm run build

    # Reinstall production dependencies cleanly from the offline store rather than
    # using `pnpm prune`, avoiding dangling symlinks and build-time nodejs shebangs
    # in the runtime closure.
    rm -rf node_modules
    CI=true pnpm install --offline --frozen-lockfile --ignore-scripts --prod

    runHook postBuild
  '';

  postBuild = ''
    # Renderer assets are loaded from a file:// URL, so the mini window logo must
    # use a path relative to its index.html.
    substituteInPlace dist_electron/renderer/assets/mini-*.js \
      --replace-fail '"/squareLogo.png"' '"./squareLogo.png"'
  '';

  installPhase = ''
    runHook preInstall

    # Create application directory
    mkdir -p $out/lib/picgo

    # Copy build outputs
    cp -r dist_electron $out/lib/picgo/
    cp -r public $out/lib/picgo/
    cp package.json $out/lib/picgo/
    cp -r node_modules $out/lib/picgo/

    # Create launcher script to set application name
    cp ${./launcher.cjs} $out/lib/picgo/.launcher.cjs

    # Create startup script
    mkdir -p $out/bin
    # PicGo uses app.isPackaged to decide whether it is running in development mode.
    # With the nixpkgs Electron wrapper the executable is still the generic electron
    # binary, so app.isPackaged is false unless we force the packaged code path.
    # https://github.com/Molunerfinn/PicGo/blob/4d92ca199b7afead168785d7375a525ca156b25f/src/main/utils/env.ts#L17-L22

    # ELECTRON_FORCE_IS_PACKAGED makes PicGo use its production resource path,
    # but with the nixpkgs Electron wrapper process.resourcesPath points to Electron
    # itself, so point PicGo at the installed public assets
    makeWrapper ${lib.getExe electron_43} $out/bin/picgo \
      --add-flags "--class=picgo" \
      --add-flags "$out/lib/picgo/.launcher.cjs" \
      --set NODE_ENV production \
      --set ELECTRON_FORCE_IS_PACKAGED 1 \
      --set STATIC_PATH "$out/lib/picgo/public" \
      --set-default ELECTRON_OZONE_PLATFORM_HINT auto \
      --chdir "$out/lib/picgo"

    # Install icons
    for size in 256x256 512x512; do
      if [ -f "build/icons/$size.png" ]; then
        mkdir -p $out/share/icons/hicolor/$size/apps
        cp "build/icons/$size.png" $out/share/icons/hicolor/$size/apps/picgo.png
      fi
    done

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "picgo";
      desktopName = "PicGo";
      genericName = "Picture Uploader";
      comment = "A simple & beautiful tool for pictures uploading";
      exec = "picgo %U";
      icon = "picgo";
      categories = [
        "Utility"
        "Graphics"
      ];
      mimeTypes = [ "x-scheme-handler/picgo" ];
      startupWMClass = "picgo";
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple tool for uploading pictures";
    longDescription = ''
      PicGo is a simple & beautiful tool for uploading pictures.
      It supports uploading images to various cloud storage services and clipboard management.
      The application features a plugin system for extending functionality.
    '';
    homepage = "https://picgo.app";
    changelog = "https://github.com/Molunerfinn/PicGo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "picgo";
    maintainers = with lib.maintainers; [ qrzbing ];
  };
})
