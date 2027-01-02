{
  lib,
  fetchFromGitHub,
  jdk25,
  jre25_minimal,
  makeWrapper,
  stripJavaArchivesHook,
  maven,
  git,
  nix-update-script,
}:

maven.buildMavenPackage (finalAttrs: {
  pname = "trimmomatic";
  version = "0.42";

  src = fetchFromGitHub {
    owner = "usadellab";
    repo = "Trimmomatic";
    rev = "v${finalAttrs.version}";
    hash = "sha256-rzJbW+v1aqhUbRCqtS1f3lvzKaL2pRdjuBNovrCRcJ8=";
  };

  mvnHash = "sha256-GRH0bBxZd3ks3ccfUV+TcNZo3tkPeKFTY15I4dqBqow=";
  mvnJdk = jdk25;

  nativeBuildInputs = [
    makeWrapper
    stripJavaArchivesHook
    git
  ];

  installPhase = ''
    runHook preInstall

    install -Dm644 target/trimmomatic-${finalAttrs.version}.jar -t $out/share/trimmomatic
    cp -r adapters $out/share/trimmomatic

    makeWrapper ${lib.getBin jre25_minimal}/bin/java $out/bin/trimmomatic \
        --add-flags "-jar $out/share/trimmomatic/trimmomatic-${finalAttrs.version}.jar"

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    changelog = "https://github.com/usadellab/Trimmomatic/releases/tag/v${finalAttrs.version}";
    description = "Flexible read trimming tool for Illumina NGS data";
    longDescription = ''
      Trimmomatic performs a variety of useful trimming tasks for illumina
      paired-end and single ended data: adapter trimming, quality trimming,
      cropping to a specified length, length filtering, quality score
      conversion.
    '';
    homepage = "http://www.usadellab.org/cms/?page=trimmomatic";
    downloadPage = "https://github.com/usadellab/Trimmomatic/releases";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [
      lib.sourceTypes.fromSource
      lib.sourceTypes.binaryBytecode # source bundles dependencies as jars
    ];
    mainProgram = "trimmomatic";
    maintainers = [ lib.maintainers.kupac ];
  };
})
