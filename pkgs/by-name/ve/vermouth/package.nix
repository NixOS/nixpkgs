{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
  kdePackages,
  qt6,
  SDL2,
  versionCheckHook,
  umu-launcher,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vermouth";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.9.0";
=======
<<<<<<< HEAD
  version = "2.9.0";
=======
  version = "2.10.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.10.0";
=======
  version = "2.9.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "dekomote";
    repo = "vermouth";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-5EZMNeu0CbLetsCTjwf5qXPscCZ10p5HIlSpNFQ63tg=";
=======
<<<<<<< HEAD
    hash = "sha256-5EZMNeu0CbLetsCTjwf5qXPscCZ10p5HIlSpNFQ63tg=";
=======
    hash = "sha256-G7//CpWN6Rr7IBH+/dxQ/L14iABlUpkvYEbv4F08BYs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-G7//CpWN6Rr7IBH+/dxQ/L14iABlUpkvYEbv4F08BYs=";
=======
    hash = "sha256-5EZMNeu0CbLetsCTjwf5qXPscCZ10p5HIlSpNFQ63tg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cmake
    qt6.qtbase
    qt6.wrapQtAppsHook
    kdePackages.extra-cmake-modules
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative

    kdePackages.kcoreaddons
    kdePackages.ki18n
    kdePackages.kirigami
    kdePackages.qqc2-desktop-style

    SDL2
  ];

  preFixup = ''
    patchelf --add-needed ${SDL2}/lib/libSDL2-2.0.so.0 $out/bin/vermouth
  '';

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${umu-launcher}/bin"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  env.QT_QPA_PLATFORM = "offscreen";
  versionCheckKeepEnvironment = [ "QT_QPA_PLATFORM" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Game and app launcher for Linux - native, Windows, and retro. KDE-first, lightweight, no frills";
    homepage = "https://github.com/dekomote/vermouth";
    changelog = "https://github.com/dekomote/vermouth/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ k900 ];
    mainProgram = "vermouth";
    platforms = lib.platforms.all;
  };
})
