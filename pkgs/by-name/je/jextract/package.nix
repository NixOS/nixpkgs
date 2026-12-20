{
  lib,
  stdenv,
  fetchFromGitHub,
  makeBinaryWrapper,
  gradle,
  jdk25,
  llvmPackages,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "jextract";
  version = "0-unstable-2026-10-14";

  src = fetchFromGitHub {
    owner = "openjdk";
    repo = "jextract";
    rev = "a2bc4e427842bfcc350ea873e90427440b3eed92";
    hash = "sha256-dRZu+TWGISBBQxxVwluaq32irN7Hv+6DMzMG3OZtuHY=";
  };

  nativeBuildInputs = [
    gradle
    makeBinaryWrapper
  ];

  __darwinAllowLocalNetworking = true;

  # See: https://github.com/NixOS/nixpkgs/issues/581487
  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  gradleFlags = [
    "-Pllvm_home=${lib.getLib llvmPackages.libclang}"
    "-Pjdk_home=${jdk25}"
  ];

  patches = [
    ./copy_lib_clang.patch
  ];

  doCheck = true;

  gradleCheckTask = "verify";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/
    cp -r ./build/jextract $out/opt/jextract
    makeBinaryWrapper "$out/opt/jextract/bin/jextract" "$out/bin/jextract"

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tool which mechanically generates Java bindings from a native library headers";
    mainProgram = "jextract";
    homepage = "https://github.com/openjdk/jextract";
    platforms = jdk25.meta.platforms;
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      jlesquembre
      sharzy
    ];
  };
}
