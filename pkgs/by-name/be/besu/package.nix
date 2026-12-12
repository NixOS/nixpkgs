{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  makeWrapper,
  jemalloc,
  jre,
  runCommand,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "besu";
  version = "24.1.2";

  src = fetchurl {
    url = "https://hyperledger.jfrog.io/artifactory/besu-binaries/besu/${finalAttrs.version}/besu-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-CC24z0+2dSeqDddX5dJUs7SX9QJ8Iyh/nAp0pqdDvwg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebangs of besu, besu-untuned and evmtool
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ jemalloc ];
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    mkdir -p $out/bin
    cp -r bin $out/
    mkdir -p $out/lib
    cp -r lib $out/
    wrapProgram $out/bin/besu \
      --set JAVA_HOME "${jre}" \
      --suffix ${
        if stdenv.hostPlatform.isDarwin then "DYLD_LIBRARY_PATH" else "LD_LIBRARY_PATH"
      } : ${lib.makeLibraryPath (lib.optional stdenv.hostPlatform.isLinux jemalloc)}
  '';

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}";
    };
    jemalloc =
      runCommand "besu-test-jemalloc"
        {
          nativeBuildInputs = [ finalAttrs.finalPackage ];
          meta.platforms = with lib.platforms; linux;
        }
        ''
          # Expect to find this string in the output, ignore other failures.
          (besu 2>&1 || true) | grep -q "# jemalloc: ${jemalloc.version}"
          mkdir $out
        '';
  };

  meta = {
    description = "Enterprise-grade Java-based, Apache 2.0 licensed Ethereum client";
    homepage = "https://www.hyperledger.org/projects/besu";
    changelog = "https://github.com/besu-eth/besu/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ mmahut ];
  };
})
