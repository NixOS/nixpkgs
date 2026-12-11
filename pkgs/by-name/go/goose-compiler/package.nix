{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  python3,
  makeWrapper,
  git,
  bash,
}:

stdenv.mkDerivation rec {
  pname = "goose-compiler";
  version = "2026.6";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "aardappel";
    repo = "goose";
    tag = "v${version}";
    hash = "sha256-JytfaaEp1sqwfHjEVfabJk/REJZZMu+aOZHPq9RP+7Y=";
  };

  patches = [
    ./core-tests.patch
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    makeWrapper
    git
  ];

  nativeCheckInputs = [
    python3
    bash
  ];

  cmakeFlags = [
    "-DGOOSE_VERSION=${version}"
    "-DGOOSE_TCC_LIB_PATH=${placeholder "out"}/lib/goose/tcclib"
    "-DGOOSE_STDLIB_PATH=${placeholder "out"}/share/goose/stdlib"
  ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    cd "$NIX_BUILD_TOP/source"

    # Stage the standard library at the configured fallback path.
    # Some tests deliberately unset GOOSE_STDLIB to verify this path.
    mkdir -p "$out/share/goose"

    cp -a \
      "$NIX_BUILD_TOP/source/stdlib" \
      "$out/share/goose/stdlib"

    python test/run_tests.py \
      --exe "$NIX_BUILD_TOP/source/build/goose" \
      --profile baseline \
      --cc native \
      --jobs "$NIX_BUILD_CORES"

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p \
      "$out/bin" \
      "$out/lib/goose" \
      "$out/share/goose"

    install -Dm755 \
      "$NIX_BUILD_TOP/source/build/goose" \
      "$out/bin/goose"

    cp -a \
      "$NIX_BUILD_TOP/source/build/tcclib" \
      "$out/lib/goose/tcclib"

    # Also install the standard library when doCheck is disabled.
    if [ ! -d "$out/share/goose/stdlib" ]; then
      cp -a \
        "$NIX_BUILD_TOP/source/stdlib" \
        "$out/share/goose/stdlib"
    fi

    # Goose uses these tools when compiling programs and building
    # external packages at runtime.
    wrapProgram "$out/bin/goose" \
      --prefix PATH : "${
        lib.makeBinPath [
          stdenv.cc
          cmake
          git
        ]
      }"

    runHook postInstall
  '';

  meta = {
    description = "Compiler for the Goose programming language";
    homepage = "https://github.com/aardappel/goose";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "goose";

    maintainers = [ ];
  };
}
