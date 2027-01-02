{
  stdenv,
  lib,
  openjdk25,
  fetchFromGitHub,
  fetchurl,
  makeDesktopItem,
  copyDesktopItems,
  makeWrapper,
  gradle_9,
}:

let
  # This package uses a pre-built version of Bellsoft's Liberica JDK.
  # The javaVersion, jdkVersion, os, architecture, and extension are used
  # to construct the download URL for the build.
  # buildType is used later, to run the correct Gradle build task.
  javaVersion = "25.0.2";
  jdkVersion = "12";
  buildArch =
    {
      x86_64-linux = {
        buildType = "Linuxx86";
        os = "linux";
        architecture = "amd64";
        extension = "tar.gz";
      };
      aarch64-linux = {
        buildType = "LinuxARM";
        os = "linux";
        architecture = "aarch64";
        extension = "tar.gz";
      };
      aarch64-darwin = {
        buildType = "MacARM";
        os = "macos";
        architecture = "aarch64";
        extension = "tar.gz";
      };
    }
    .${stdenv.hostPlatform.system}
      or (throw "universal-pokemon-randomizer-fvx: unsupported system ${stdenv.hostPlatform.system} for package");
  openjdkPrebuilt = fetchurl {
    url = "https://download.bell-sw.com/java/${javaVersion}+${jdkVersion}/bellsoft-jdk${javaVersion}+${jdkVersion}-${buildArch.os}-${buildArch.architecture}.${buildArch.extension}";
    hash =
      {
        x86_64-linux = "sha256-jcP0RRsK/+AKbU2gqiMxJAv30UKjU/9SlnNQH4vQnEo=";
        aarch64-linux = "sha256-m8Sy63vit9Hkgb+DxshttTdbXlaSWwg9PU7yENz24Lg=";
        aarch64-darwin = "sha256-B5WqizYxg5qKtBqUy5TqVnJ/pi4nSZGVU9iWWrPSG28=";
        # In order to get the hash, use nix-prefetch-url <url>, and then
        # use the outputted hash in nix-hash --to-sri --type sha256 'hash'
      }
      .${stdenv.hostPlatform.system};
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "universal-pokemon-randomizer-fvx";
  version = "1.6.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "upr-fvx";
    repo = "universal-pokemon-randomizer-fvx";
    tag = "vFVX${finalAttrs.version}";
    hash = "sha256-IUM47xeJWfdnmH/wc0vSwxV9U766ymTry+SqFghlX34=";
  };

  nativeBuildInputs = [
    makeWrapper
    gradle_9
    copyDesktopItems
  ];

  patches = [
    ./0001-Provide-BellSoft-Liberica.patch
    ./0002-Change-file-picker-starting-directory.patch
    ./0003-Change-config-path.patch
  ];

  mitmCache = gradle_9.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json; # To generate a new ./deps.json, run $(nix build .#universal-pokemon-randomizer-fvx.mitmCache.updateScript --print-out-paths)
  };

  # This is required for using mitm-cache on Darwin
  __darwinAllowLocalNetworking = true;

  gradleBuildTask = "random:moveIntoReleaseDir${buildArch.buildType}";

  gradleFlags = [
    "-PjmodsArchive=${openjdkPrebuilt}"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/${finalAttrs.pname}
    cp -R random/build/target/Linux_x86/data $out/share/${finalAttrs.pname}/data

    mkdir -p $out/bin
    makeWrapper ${lib.getExe openjdk25} $out/bin/${finalAttrs.pname} \
      --add-flags "-Xmx4608M -jar $out/bin/UPR-FVX.jar please-use-the-launcher"
    cp random/build/target/Linux_x86/UPR-FVX.jar $out/bin

    runHook postInstall
  '';

  postPatch = ''
    substituteInPlace random/src/main/java/com/uprfvx/random/customnames/CustomNamesSet.java \
      --replace-fail '"data/trainer_and_mon_names"' '"${placeholder "out"}/share/${finalAttrs.pname}/data/trainer_and_mon_names"'
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "universal-pokemon-randomizer-fvx";
      exec = "universal-pokemon-randomizer-fvx";
      comment = "Pokémon game randomizer for generations 1-7";
      desktopName = "Universal Pokemon Randomizer FVX";
      icon = "${finalAttrs.src}/docs/src/assets/images/gen5_pokeball.png";
    })
  ];

  meta = {
    description = "Pokémon game randomizer for generations 1-7";
    homepage = "https://upr-fvx.github.io/universal-pokemon-randomizer-fvx/";
    changelog = "https://github.com/upr-fvx/universal-pokemon-randomizer-fvx/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ hypnoticocelot ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "universal-pokemon-randomizer-fvx";
  };
})
