{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  nodejs,
  yq,
  electron_43,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  nix-update-script,
}:
let
  electron = electron_43;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "greenlight-stream";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.4.2-unstable-2026-11-23";
=======
<<<<<<< HEAD
  version = "2.4.2-unstable-2026-11-23";
=======
  version = "2.4.2-unstable-2026-12-07";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.4.2-unstable-2026-12-07";
=======
  version = "2.4.2-unstable-2026-11-23";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "unknownskl";
    repo = "greenlight";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "ea0f9ec3fbc6657ad1396f40fb5274d0096a90b6";
    hash = "sha256-bQiQNh7TuyUkfepueGsMjGhwqvREPBUuLAPRt1Apxsk=";
=======
<<<<<<< HEAD
    rev = "ea0f9ec3fbc6657ad1396f40fb5274d0096a90b6";
    hash = "sha256-bQiQNh7TuyUkfepueGsMjGhwqvREPBUuLAPRt1Apxsk=";
=======
    rev = "ed35a59dbf3ab600a57da480983bb681f5520ac9";
    hash = "sha256-LlkPe0PYA7ZIkVrzho/bsy138iGQXP9TkbWfN/jDGyM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "ed35a59dbf3ab600a57da480983bb681f5520ac9";
    hash = "sha256-LlkPe0PYA7ZIkVrzho/bsy138iGQXP9TkbWfN/jDGyM=";
=======
    rev = "ea0f9ec3fbc6657ad1396f40fb5274d0096a90b6";
    hash = "sha256-bQiQNh7TuyUkfepueGsMjGhwqvREPBUuLAPRt1Apxsk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-COARtoHtl0mvBc3xDU3penziE4bpouODcZnogfbF4A8=";
=======
<<<<<<< HEAD
    hash = "sha256-COARtoHtl0mvBc3xDU3penziE4bpouODcZnogfbF4A8=";
=======
    hash = "sha256-lRLKd7XV5VzdrlY2R65OdpWkSF9pRdHEriY810kSgI0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lRLKd7XV5VzdrlY2R65OdpWkSF9pRdHEriY810kSgI0=";
=======
    hash = "sha256-COARtoHtl0mvBc3xDU3penziE4bpouODcZnogfbF4A8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    yarnConfigHook
    nodejs
    yq
    makeWrapper
    copyDesktopItems
  ];

  postPatch = ''
    yq -i -y ".electronDist = \"${electron.dist}\" |
      .electronVersion = \"${electron.version}\" |
      .linux.target = [\"dir\"]" packages/desktop/electron-builder.yml
  '';

  buildPhase = ''
    runHook preBuild

    yarn --offline desktop build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 packages/desktop/dist/linux-unpacked/resources/app.asar \
      $out/share/greenlight-stream/app.asar
    install -Dm644 packages/desktop/flatpak/io.github.unknownskl.greenlight.png \
      $out/share/icons/hicolor/512x512/apps/greenlight-stream.png

    makeWrapper ${lib.getExe electron} $out/bin/greenlight-stream \
      --add-flags $out/share/greenlight-stream/app.asar \
      --inherit-argv0

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "greenlight-stream";
      exec = "greenlight-stream %U";
      icon = "greenlight-stream";
      desktopName = "Greenlight";
      genericName = "Xbox Cloud Gaming Client";
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "Utility"
      ];
      startupWMClass = "Greenlight";
    })
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Client for xCloud and Xbox home streaming";
    homepage = "https://github.com/unknownskl/greenlight";
    downloadPage = "https://github.com/unknownskl/greenlight/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ duckysocks22 ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "greenlight-stream";
  };
})
