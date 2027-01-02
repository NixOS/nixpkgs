{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  runCommand,
  writeTextDir,
  nix-update-script,
  replaceVars,
  cmake,
  curl,
  curlpp,
  argparse,
  fmt,
  nlohmann_json,
  pugixml,
  qt6,
  spdlog,
  steam-run,
  buildDayZLauncher ? false,
}:
let
  # Upstream always builds curlpp from source (its "system curlpp" check is a
  # hard-coded failure) and then expects a `curlpp_static` target, which it gives
  # PRIVATE compile options, so it can't be an IMPORTED or INTERFACE library.
  # Hand it a stand-in project instead that links the nixpkgs curlpp.
  curlppShim = writeTextDir "CMakeLists.txt" ''
    cmake_minimum_required(VERSION 3.21)
    project(curlpp-nixpkgs-shim LANGUAGES CXX)
    find_package(CURL REQUIRED)
    file(WRITE "''${CMAKE_CURRENT_BINARY_DIR}/empty.cpp" "")
    add_library(curlpp_static OBJECT "''${CMAKE_CURRENT_BINARY_DIR}/empty.cpp")
    target_link_libraries(curlpp_static INTERFACE curlpp CURL::libcurl)
  '';

  # The zip uses backslash path separators, which makes `unzip` (and therefore
  # fetchzip) bail out. CMake's extractor handles it fine.
  steamworksSdk =
    runCommand "steamworks-sdk-1.53"
      {
        nativeBuildInputs = [ cmake ];
        src = fetchurl {
          url = "https://github.com/julianxhokaxhiu/SteamworksSDKCI/releases/download/1.53/SteamworksSDK-v1.53.0_x64.zip";
          hash = "sha256-6PQGaPsaxBg/MHVWw2ynYW6LaNSrE9Rd9Q9ZLKFGPFA=";
        };
      }
      ''
        mkdir -p $out
        cd $out
        cmake -E tar xf $src
      '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = if buildDayZLauncher then "dayz-linux-launcher" else "arma3-unix-launcher";
  version = "461";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "muttleyxd";
    repo = "arma3-unix-launcher";
    tag = "commit-${finalAttrs.version}";
    hash = "sha256-UUkB/AVSOUVd78n/jAk6txQV0RsM5v6VMF9pGK1T5BQ=";
  };

  patches = [
    # use steam-run when running the game directly
    (replaceVars ./steam-run.patch {
      steamRun = lib.getExe steam-run;
    })
  ];

  nativeBuildInputs = [
    cmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    argparse
    curl
    curlpp
    fmt
    nlohmann_json
    pugixml
    qt6.qtbase
    qt6.qtsvg
    spdlog
  ];

  cmakeFlags = [
    "-Wno-dev"
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_CURLPP" "${curlppShim}")
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_STEAMWORKSSDK" "${steamworksSdk}")
    (lib.cmakeBool "BUILD_DAYZ_LAUNCHER" buildDayZLauncher)
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=commit-(.*)" ]; };

  meta = {
    homepage = "https://github.com/muttleyxd/arma3-unix-launcher/";
    description =
      if buildDayZLauncher then
        "Clean, intuitive DayZ SA Launcher"
      else
        "Clean, intuitive Arma 3 Launcher";
    license =
      with lib.licenses;
      AND [
        mit
        valveSDK
      ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ DrymarchonShaun ];
    mainProgram = finalAttrs.pname;
    platforms = [ "x86_64-linux" ];
  };
})
