{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  python3,
  perl,
}:

let
  # Subproject tarballs and wrapdb patches from worker/subprojects/*.wrap
  subprojectFiles = map fetchurl (lib.importJSON ./mediasoup-subprojects.json);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mediasoup-worker";
  version = "3.32.2";

  src = fetchurl {
    url = "https://registry.npmjs.org/mediasoup/-/mediasoup-${finalAttrs.version}.tgz";
    hash = "sha256-iBAwYYGFJ/y8qhQ1UlgWRv96BnIzbTN6n/GqjI3lfnY=";
  };

  sourceRoot = "package/worker";

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3
    perl
  ];

  postUnpack = ''
    mkdir -p "$sourceRoot/subprojects/packagecache"
    ${lib.concatMapStringsSep "\n" (f: ''
      ln -s "${f}" "$sourceRoot/subprojects/packagecache/${f.name}"
    '') subprojectFiles}
  '';

  mesonBuildType = "release";

  mesonAutoFeatures = "auto";

  mesonFlags = [
    "-Db_ndebug=true"
  ];

  # Only build and install the mediasoup-worker binary (skips catch2/fuzzer targets).
  ninjaFlags = [ "mediasoup-worker" ];

  installPhase = ''
    runHook preInstall

    install -Dm755 mediasoup-worker "$out/bin/mediasoup-worker"

    runHook postInstall
  '';

  meta = {
    description = "C++ SFU media worker binary for mediasoup";
    homepage = "https://mediasoup.org/";
    license = lib.licenses.isc;
    mainProgram = "mediasoup-worker";
    platforms = lib.platforms.linux;
  };
})
