{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "untcc";
  version = "1.1";

  src = fetchFromGitHub {
    owner = "sunnyyoung";
    repo = "untcc";
    tag = finalAttrs.version;
    hash = "sha256-tWXGyfmjgL3Oin93gOtlVHPr7YN0n5bQgc8UKvMw3qM=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  dontConfigure = true;

  # Apple Clang names this key ptrauth_key_block_function; upstream Clang
  # exposes the same key as ptrauth_key_asia.
  postPatch = ''
    substituteInPlace Sources/Remote.m \
      --replace-fail ptrauth_key_block_function ptrauth_key_asia
  '';

  buildPhase = ''
    runHook preBuild

    $CC -arch arm64e -std=gnu17 -mmacosx-version-min=15.0 \
      -DUNTCC_VERSION='"${finalAttrs.version}"' \
      -fobjc-arc -O2 -c Sources/main.m -o main.o
    $CC -arch arm64e -std=gnu17 -mmacosx-version-min=15.0 \
      -fblocks -fno-objc-arc -fno-stack-protector -fno-builtin \
      -fno-asynchronous-unwind-tables -fno-unwind-tables \
      -c Sources/Remote.m -o Remote.o
    $CC -arch arm64e -mmacosx-version-min=15.0 \
      main.o Remote.o \
      -framework Foundation -framework CoreFoundation \
      -framework ApplicationServices -framework CoreGraphics \
      -o untcc

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 untcc "''${outputs[out]}/bin/untcc"
    runHook postInstall
  '';

  meta = {
    description = "In-memory TCC bypass for macOS";
    homepage = "https://github.com/sunnyyoung/untcc";
    license = lib.licenses.mit;
    mainProgram = "untcc";
    maintainers = [ lib.maintainers.NikoPit ];
    platforms = [ "aarch64-darwin" ];
  };
})
