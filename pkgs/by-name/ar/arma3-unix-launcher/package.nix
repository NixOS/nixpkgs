{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  argparse,
  cmake,
  curl,
  curlpp,
  doctest,
  fmt,
  nix-update-script,
  nlohmann_json,
  pugixml,
  qt6,
  replaceVars,
  spdlog,
  srcOnly,
  steam-run,
  trompeloeil,
  buildDayZLauncher ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "arma3-unix-launcher";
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

  # https://github.com/muttleyxd/arma3-unix-launcher/issues/269
  # doctest 2.5 moved color_to_stream
  postPatch = ''
    substituteInPlace cmake/external_dependencies.cmake \
      --replace-fail "${finalAttrs.passthru.steamworks-sdk.url}" "${finalAttrs.passthru.steamworks-sdk}" \
      --replace-fail "target_compile_options(curlpp_static PRIVATE -fpermissive)" \
        "target_compile_options(curlpp_static PRIVATE -fpermissive)
         target_include_directories(curlpp_static PUBLIC \''${curlpp_SOURCE_DIR}/include)"
    substituteInPlace tests/unit/default_test_reporter.hpp \
      --replace-fail "doctest::color_to_stream" "doctest::detail::color_to_stream"
  '';

  nativeBuildInputs = [
    cmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    argparse
    curl
    fmt
    nlohmann_json
    pugixml
    qt6.qtbase
    qt6.qtsvg
    spdlog
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_DAYZ_LAUNCHER" buildDayZLauncher)
    (lib.cmakeBool "RUN_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_CURLPP" "${srcOnly curlpp}")
  ];

  doCheck = true;

  checkInputs = [
    doctest
    trompeloeil
  ];

  # bundled curlpp installs itself
  postInstall = ''
    rm -r $out/bin/curlpp-config $out/include $out/lib
  '';

  passthru = {
    steamworks-sdk = fetchurl {
      url = "https://github.com/julianxhokaxhiu/SteamworksSDKCI/releases/download/1.53/SteamworksSDK-v1.53.0_x64.zip";
      hash = "sha256-6PQGaPsaxBg/MHVWw2ynYW6LaNSrE9Rd9Q9ZLKFGPFA=";
    };
    updateScript = nix-update-script { extraArgs = [ "--version-regex=commit-(.*)" ]; };
  };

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
