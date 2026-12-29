{
  apple-sdk,
  lib,
  stdenv,
  swift,
  swiftpm,
}:

stdenv.mkDerivation {
  name = "test-swiftpm-private-frameworks";
  src = ./src;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    apple-sdk.privateFrameworksHook
    swift
    swiftpm
  ];

  installPhase = ''
    runHook preInstall

    test -x "$(swiftpmBinPath)/private-frameworks"
    touch "$out"

    runHook postInstall
  '';

  meta.platforms = lib.platforms.darwin;
}
