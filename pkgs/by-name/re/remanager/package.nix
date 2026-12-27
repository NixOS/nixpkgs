{
  buildGo126Module,
  copyDesktopItems,
  fetchFromGitHub,
  fetchNpmDeps,
  lib,
  nodejs,
  npmHooks,
  pkg-config,
  wails3,
  webkitgtk_6_0,
  gtk4,
}:
buildGo126Module (
  finalAttrs:
  let
    wails3src = "${
      fetchFromGitHub {
        owner = "wailsapp";
        repo = "wails";
        tag = "v3.0.0";
        hash = "sha256-7t4mFX9laPX2pvoom7qSCm/TxxPIWey2u0f3kDjqQFU=";
      }
    }/v3";
  in
  {
    __structuredAttrs = true;
    pname = "remanager";
    version = "2.0.1";
    src = fetchFromGitHub {
      owner = "rmitchellscott";
      repo = "reManager";
      tag = "v${finalAttrs.version}";
      hash = "sha256-shaqIwIrH3iqnb5JdjVo3pgVY7DFnfLgxWjS9kM/nhc=";
    };

    vendorHash = "sha256-W4O1opxLcOL8o1D1mLwiUVcXAuxbN0Gbp9KUpBeCQ00=";

    nativeBuildInputs = [
      copyDesktopItems
      nodejs
      npmHooks.npmConfigHook
      pkg-config
      wails3
    ];

    buildInputs = [
      webkitgtk_6_0
      gtk4
    ];

    # Just build the main package
    subPackages = [ "./." ];

    # remanager wants to patch their own copy of wails-v3 source
    postPatch = ''
      mkdir -p third_party
      ln -s ${wails3src} third_party/wails-v3
    '';

    env = {
      npmDeps = fetchNpmDeps {
        src = "${finalAttrs.src}/frontend";
        hash = "sha256-535c/2f6OtiZtlsQKlQfFMSivmMlSd3LRRXRbj9pPFg=";
      };
      npmRoot = "frontend";
    };

    preBuild = ''
      cd frontend
      npm install
      npm run build
      cd ..
    '';

    tags = [ "production" ];

    ldflags = [
      "-s"
      "-w"
      "-X main.version=${finalAttrs.version}"
    ];

    desktopItems = [ "${finalAttrs.src}/flatpak/io.scottlabs.reManager.desktop" ];

    postInstall = ''
      mkdir -p $out/share/icons/hicolor/scalable/apps
      cp assets/icon.svg $out/share/icons/hicolor/scalable/apps/io.scottlabs.reManager.svg
    '';

    meta = {
      mainProgram = "reManager";
      description = "Desktop app for managing mods on reMarkable tablets";
      homepage = "https://github.com/rmitchellscott/reManager";
      license = lib.licenses.gpl3;
      maintainers = with lib.maintainers; [ Mop-u ];
    };
  }
)
