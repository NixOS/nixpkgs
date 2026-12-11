{
  lib,
  fetchurl,
  stdenv,
  jre,
  makeWrapper,
  nix-update-script,
  jdk25,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kotlin-cli";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.14.1";

  src = fetchurl {
    url = "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/${finalAttrs.version}/kotlin-cli-${finalAttrs.version}-dist.tgz";
    hash = "sha256-OftffgvVFIoC9VGeiNeHUvsE5xndsIYlj/V+lNg8D8s=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.15.0";

  src = fetchurl {
    url = "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/${finalAttrs.version}/kotlin-cli-${finalAttrs.version}-dist.tgz";
    hash = "sha256-sbvT+klXcdTA8fNa1F0kV++95osLTa2qmM+HkNtF4/A=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.14.1";

  src = fetchurl {
    url = "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/${finalAttrs.version}/kotlin-cli-${finalAttrs.version}-dist.tgz";
    hash = "sha256-OftffgvVFIoC9VGeiNeHUvsE5xndsIYlj/V+lNg8D8s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
  sourceRoot = ".";
  dontBuild = true;
  nativeBuildInputs = [ makeWrapper ];

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    mkdir -p $out/share/kotlin-cli
    cp -r * $out/share/kotlin-cli/

    mkdir -p $out/bin
    chmod +x $out/share/kotlin-cli/bin/launcher.sh

    # Override amper runtime JVM.
    sed -i 's|^[[:space:]]*jre_url=.*|  jre_url=""|' $out/share/kotlin-cli/bin/launcher.sh
    sed -i 's|^[[:space:]]*jre_target_dir=.*|  jre_target_dir="${jdk25}"|' $out/share/kotlin-cli/bin/launcher.sh

    # Create the missing .flag file to satisfy the runtime check
    touch $out/share/kotlin-cli/.flag

    # Override kotlin toolchain launcher JVM.
    makeWrapper $out/share/kotlin-cli/bin/launcher.sh $out/bin/kotlin \
      --set KOTLIN_CLI_JAVA_HOME "${jdk25.home}"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--url=https://github.com/JetBrains/kotlin-toolchain"
      "--version-regex=^v(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "Kotlin Toolchain CLI";
    homepage = "https://github.com/JetBrains/kotlin-toolchain";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      dshatz
      SubhrajyotiSen
    ];
    platforms = jre.meta.platforms;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    mainProgram = "kotlin";
  };
})
