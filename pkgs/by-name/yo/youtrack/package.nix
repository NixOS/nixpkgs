{
  lib,
  stdenvNoCC,
  dockerTools,
  makeBinaryWrapper,
  # youtrack requires jdk, not jdk-headless for some features like generating excel reports.
  # If you don't need those features, you can override it with jdk = jdk_headless instead.
  jdk21,
  gawk,
}:

let
  path = lib.makeBinPath [
    gawk
    jdk21
  ];

in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "youtrack";
  version = "2026.3.21046";

  src = dockerTools.exportImage {
    diskSize = 8192;
    fromImage = dockerTools.pullImage {
      imageName = "jetbrains/youtrack";
      arch = "amd64";
      imageDigest = "sha256:ef7438d08d59e1a7db6ce8cff62a7ae7e6eb42bc0ee50331bda0d42bfee29a5f";
      hash = "sha256-Mdp8dl+/D5/sTrOiRqVAY5eB7GbCB071cbKnMvBGkuE=";
    };
  };
  unpackPhase = ''
    mkdir source
    tar -C source -xvf $src ./opt/youtrack
    cd source
  '';

  nativeBuildInputs = [ makeBinaryWrapper ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r opt/youtrack/* $out
    chmod -R u+w $out/bin
    substituteInPlace $out/bin/entrypoint --replace-fail \
      install=/opt/youtrack \
      install=$out
    substituteInPlace $out/bin/entrypoint --replace-fail \
      '[ -f "$conf/internal/bundle.properties" ]' \
      '[ -f "$conf/internal/bundle.properties" -a -z "$YOUTRACK_SKIP_RING_MIGRATOR" ]'
    wrapProgram $out/bin/entrypoint \
      --prefix PATH : "${path}" \
      --set JAVA_HOME ${jdk21}
    wrapProgram $out/bin/youtrack \
      --prefix PATH : "${path}" \
      --set JAVA_HOME ${jdk21}
    rm -rf $out/internal/java
    runHook postInstall
  '';

  passthru.java = jdk21;

  meta = {
    description = "Issue tracking and project management tool for developers";
    maintainers = [ lib.maintainers.leona ];
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = [ "x86_64-linux" ];
    # https://www.jetbrains.com/youtrack/buy/license.html
    license = lib.licenses.unfree;
  };
})
