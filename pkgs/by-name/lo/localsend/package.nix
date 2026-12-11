{
  lib,
  fetchFromGitHub,
  fetchurl,
  flutter341,
  replaceVars,
  rustPlatform,
  stdenvNoCC,

  # nativeBuildInputs
  copyDesktopItems,
  makeBinaryWrapper,
  makeDesktopItem,
  undmg,

  # buildInputs
  libayatana-appindicator,

  # runtimeDependencies
  zlib,

  # passthru
  nixosTests,
}:
let
  pname = "localsend";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.18.0";
=======
<<<<<<< HEAD
  version = "1.18.0";
=======
  version = "1.19.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.19.1";
=======
  version = "1.18.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "Open source cross-platform alternative to AirDrop";
    homepage = "https://localsend.org/";
    donationPage = "https://localsend.org/donate";
    downloadPage = "https://github.com/localsend/localsend/releases";
    changelog = "https://github.com/localsend/localsend/blob/HEAD/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      sikmir
      linsui
      pandapip1
      prince213
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      sachin-sankar
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      sachin-sankar
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ];
  };
in
if stdenvNoCC.hostPlatform.isDarwin then
  import ./darwin.nix {
    inherit
      pname
      version
      meta

      lib
      fetchurl
      stdenvNoCC

      makeBinaryWrapper
      undmg
      ;
  }
else
  import ./linux.nix {
    inherit
      pname
      version
      meta

      lib
      fetchFromGitHub
      flutter341
      replaceVars
      rustPlatform
      stdenvNoCC

      copyDesktopItems
      makeDesktopItem

      libayatana-appindicator
      zlib

      nixosTests
      ;
  }
