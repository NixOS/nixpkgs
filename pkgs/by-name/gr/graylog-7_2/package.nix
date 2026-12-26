{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  bash,
  openjdk21_headless,
  systemdLibs,
  coreutils,
  procps,
  which,
  nix-update-script,
  nixosTests,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "graylog_7.2";
  version = "7.2.3";

  src = fetchurl {
    url = "https://packages.graylog2.org/releases/graylog/graylog-${finalAttrs.version}.tgz";
    hash = "sha256-QQ/cuT0vJRHQZ5YJQQMfOenBnMxYaw8MsJFa0vq8p8c=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ bash ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r {graylog.jar,bin,plugin} $out
    wrapProgram $out/bin/graylogctl \
      --set-default JAVA_HOME ${openjdk21_headless} \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          procps
          which
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ systemdLibs ]}

    runHook postInstall
  '';

  passthru = {
    tests = { inherit (nixosTests) graylog; };
    updateScript = nix-update-script {
      extraArgs = [
        "--url=https://github.com/Graylog2/graylog2-server"
        "--version-regex=^(7\\.2\\.[0-9]+)$"
      ];
    };
  };

  meta = {
    description = "Open source log management solution";
    homepage = "https://www.graylog.org/";
    changelog = "https://github.com/Graylog2/graylog2-server/releases/tag/${finalAttrs.version}";
    license = lib.licenses.sspl;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ bbenno ];
    mainProgram = "graylogctl";
    platforms = lib.platforms.linux;
  };
})
