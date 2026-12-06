{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  cmake,
  curl,
  curlpp,
  fmt,
  nix-update-script,
  nlohmann_json,
  qt5,
  replaceVars,
  spdlog,
  srcOnly,
  steam-run,
  buildDayZLauncher ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "arma3-unix-launcher";
  version = "420";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "muttleyxd";
    repo = "arma3-unix-launcher";
    tag = "commit-${finalAttrs.version}";
    hash = "sha256-QY3zDtfZt2ifF69Jzp0Ls1SpDCliKdkwLaGFXneT79o=";
  };

  patches = [
    # prevent CMake from trying to get libraries on the internet
    (replaceVars ./dont_fetch_dependencies.patch {
      argparse_src = fetchFromGitHub {
        owner = "p-ranav";
        repo = "argparse";
        rev = "45664c4e9f05ff287731a9ff8b724d0c89fb6e77";
        hash = "sha256-qLD9zD6hbItDn6ZHHWBXrAWhySvqcs40xA5+C/5Fkhw=";
      };
      curlpp_src = srcOnly curlpp;
      fmt_src = fmt;
      nlohmann_json_src = nlohmann_json;
      pugixml_src = fetchFromGitHub {
        owner = "muttleyxd";
        repo = "pugixml";
        rev = "simple-build-for-a3ul";
        hash = "sha256-FpREdz6DbhnLDGOuQY9rU17SSd6ngA4WfO0kGHqGJPM=";
      };
      spdlog_src = spdlog;
      steamworkssdk_src = fetchurl {
        url = "https://github.com/julianxhokaxhiu/SteamworksSDKCI/releases/download/1.53/SteamworksSDK-v1.53.0_x64.zip";
        hash = "sha256-6PQGaPsaxBg/MHVWw2ynYW6LaNSrE9Rd9Q9ZLKFGPFA=";
      };
      # Only required for testing?
      doctest_src = null;
      trompeloeil_src = null;
    })

    # use steam-run when running the game directly
    (replaceVars ./steam-run.patch {
      steamRun = lib.getExe steam-run;
    })
  ];

  nativeBuildInputs = [
    cmake
    qt5.wrapQtAppsHook
  ];

  buildInputs = [
    curl
    curlpp
    fmt
    qt5.qtbase
    qt5.qtsvg
    spdlog
  ];

  cmakeFlags = [
    "-Wno-dev"
    (lib.cmakeBool "BUILD_DAYZ_LAUNCHER" buildDayZLauncher)
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=commit-(.*)" ]; };

  meta = {
    description = "Clean, intuitive Arma 3 + DayZ SA Launcher";
    homepage = "https://github.com/muttleyxd/arma3-unix-launcher/";
    license =
      with lib.licenses;
      AND [
        mit
        unfree
      ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ DrymarchonShaun ];
    platforms = [ "x86_64-linux" ];
    mainProgram = if buildDayZLauncher then "dayz-linux-launcher" else "arma3-unix-launcher";
  };
})
