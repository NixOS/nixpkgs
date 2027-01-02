{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchSwiftPMDeps,
  swift,
  swiftpm,
  sqlite,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "needle";
  version = "0.25.1";

  src = fetchFromGitHub {
    owner = "uber";
    repo = "needle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EHkyLT0FPq3b7v7FyPfoVSCRUwxtXl4leU0HHiPRDNI=";
  };

  sourceRoot = "${finalAttrs.src.name}/Generator";

  # Upstream doesn't ship a Package.resolved (it's gitignored).
  postPatch = ''
    cp ${./Package.resolved} Package.resolved
  '';

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      postPatch
      ;
    hash = "sha256-rSMUoflldEWasRxjfpGF/sJQ7BFt2GWvq948fmZJbW4=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
  ];

  propagatedBuildInputs = [ sqlite ];

  # Using Swift Build doesn’t work. It fails to build Swift Syntax when it references its SPIs.
  swiftpmFlags = [ "--build-system=native" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$(swiftpmBinPath)"/needle $out/bin/needle
    runHook postInstall
  '';

  meta = {
    description = "Compile-time safe Swift dependency injection framework";
    homepage = "https://github.com/uber/needle";
    license = lib.licenses.asl20;
    mainProgram = "needle";
    maintainers = with lib.maintainers; [ matteopacini ];
    platforms = lib.platforms.darwin;
  };
})
