{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  glibcLocales,
  libuuid,
  sqlite,
  httpSupport ? true,
  curl,
  cliSupport ? true,
  linenoiseSupport ? cliSupport,
  linenoise,
  enableLTO ? stdenv.cc.isGNU,
  versionCheckHook,
}:

assert enableLTO -> stdenv.cc.isGNU;

stdenv.mkDerivation (finalAttrs: {
  pname = "dictu";
  version = "0.31.0";

  src = fetchFromGitHub {
    owner = "dictu-lang";
    repo = "dictu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gJwVly7O7Ni9NT65aBbHxT6ObTBcHCrTG3AtLeY6dyQ=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    libuuid
    sqlite
  ]
  ++ lib.optional httpSupport curl
  ++ lib.optional linenoiseSupport linenoise;

  patches = [
    ./0001-force-sqlite-to-be-found.patch
  ];

  postPatch = lib.optionalString (!enableLTO) ''
    sed -i src/CMakeLists.txt \
        -e 's/-flto/${lib.optionalString stdenv.cc.isGNU "-Wno-error=format-truncation"}/'
  '';

  # bcrypt magic value triggers gcc 15 -Wunterminated-string-initialization.
  # curl_easy_setopt calls with an int literal trigger -Wattribute-warning.
  env.NIX_CFLAGS_COMPILE = toString [
    "-Wno-error=unterminated-string-initialization"
    "-Wno-error=attribute-warning"
  ];

  cmakeFlags = [
    "-DBUILD_CLI=${if cliSupport then "ON" else "OFF"}"
    "-DDISABLE_HTTP=${if httpSupport then "OFF" else "ON"}"
    "-DDISABLE_LINENOISE=${if linenoiseSupport then "OFF" else "ON"}"
  ]
  ++ lib.optionals enableLTO [
    # TODO: LTO with LLVM
    "-DCMAKE_AR=${stdenv.cc.cc}/bin/gcc-ar"
    "-DCMAKE_RANLIB=${stdenv.cc.cc}/bin/gcc-ranlib"
  ];

  postBuild = ''
    cd .. # move out of cmakeBuildDir
  '';

  doCheck = cliSupport;

  # the string tests call setlocale with en_US.UTF-8
  nativeCheckInputs = lib.optional stdenv.hostPlatform.isLinux glibcLocales;

  preCheck = ''
    # the tests that spawn processes fail in the build sandbox, the ffi test
    # needs an example library that is not built
    sed -i tests/runTests.du \
        -e '/http/d' \
        -e '/process/d' \
        -e '/ffi/d'
    sed -i tests/path/import.du \
        -e '/isSymbolicLink/d'
    sed -i tests/system/import.du \
        -e '/process/d'
    sed -i tests/path/realpath.du \
        -e 's/usr/build/g'
    sed -i tests/path/isDir.du \
        -e "s,/usr/bin,$PWD," \
        -e '/home/d'
  '';

  checkPhase = ''
    runHook preCheck
    # `ci` skips the tests that need a terminal
    ./dictu tests/runTests.du ci
  '';

  installPhase = ''
    mkdir -p $out
    cp -r src/include $out/include
    mkdir -p $out/lib
    cp build/src/libdictu_api* $out/lib
  ''
  + lib.optionalString cliSupport ''
    install -Dm755 dictu $out/bin/dictu
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = cliSupport;

  meta = {
    changelog = "https://github.com/dictu-lang/Dictu/releases/tag/v${finalAttrs.version}";
    description = "High-level dynamically typed, multi-paradigm, interpreted programming language";
    mainProgram = "dictu";
    homepage = "https://dictu-lang.com";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.all;
    broken = stdenv.hostPlatform.isDarwin; # never built on Hydra https://hydra.nixos.org/job/nixpkgs/staging-next/dictu.x86_64-darwin
  };
})
