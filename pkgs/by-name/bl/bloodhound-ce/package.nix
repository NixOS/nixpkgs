{
  buildGo127Module,
  fetchFromGitHub,
  fetchurl,
  lib,
  makeWrapper,
  nodejs,
  p7zip,
  python3,
  stdenv,
  replaceVars,
  versionCheckHook,
  yarn-berry_4,
}:
let
  inherit (lib)
    concatLines
    mapAttrs'
    mapAttrsToList
    pipe
    ;
  inherit (lib.versions) major minor patch;

  # reference: https://github.com/SpecterOps/BloodHound/blob/main/dockerfiles/bloodhound.Dockerfile

  pname = "bloodhound-ce";
  version = "9.11.2";

  src = fetchFromGitHub {
    owner = "SpecterOps";
    repo = "BloodHound";
    tag = "v${version}";
    hash = "sha256-76O/eokeDGz9TwDXdFmscYbR9xOLQOOxAOL+BLuKQdQ=";

    postFetch = ''
      cd $out
      patch -p1 < ${
        (replaceVars ./yarn-fix.patch {
          YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry_4.lockfileVersion;
        })
      }
    '';
  };

  yarn-berry = yarn-berry_4;

  frontend = stdenv.mkDerivation (finalAttrs: {
    pname = "bloodhound-ce-frontend";
    inherit src version;

    nativeBuildInputs = [
      nodejs
      yarn-berry
      yarn-berry.yarnBerryConfigHook

      # for node-gyp builds
      (python3.withPackages (
        p: with p; [
          distutils
        ]
      ))
    ];

    missingHashes = ./missing-hashes.json;

    offlineCache = yarn-berry.fetchYarnBerryDeps {
      inherit (finalAttrs) missingHashes src;
      hash = "sha256-W2Nwvcg6VIo0MQyyEnUdYGbHdITnAsd2FJl262L17Mg=";
    };

    prePatch = ''
      sed -i '/npmMinimalAgeGate/d' .yarnrc.yml
    '';

    preConfigure = ''
      export JOBS=$NIX_BUILD_CORES
    '';

    buildPhase = ''
      runHook preBuild
      yarn build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      cp -r cmd/ui/dist $out
      runHook postInstall
    '';
  });

  azurehoundVersion = "3.1.6";
  sharphoundVersion = "2.18.0";

  azurehoundHashes = {
    darwin_amd64 = "sha256-ZYX8ENX/lmHscMRMmnKv2b6FevzE4fbrjQu3ShNeBck=";
    darwin_arm64 = "sha256-bV888hcr7/Q4nimQA0///5oMka3D3lyljz9Ma0ZqGbE=";
    linux_amd64 = "sha256-QqN0WHlHqu7oJ1Ole4lAu6NCiGu7GCu5MMWzP4lgoDc=";
    linux_arm64 = "sha256-nA2aYw/0cAJl11opErLKz7Q4MFs9K/Lv1wfO2VUbFn0=";
    windows_amd64 = "sha256-F/Gp10LHscUDglnyN8FuIZocfuBJxKjMdO7zXgjyHTk=";
    windows_arm64 = "sha256-/lpXSlgL+TPaRGiaU1n0Jri/v/HFAfNJewKSeZKtLXU=";
  };

  azurehoundSources = mapAttrs' (name: hash: {
    name = "azurehound_${name}";
    value = fetchurl {
      url = "https://github.com/SpecterOps/AzureHound/releases/download/v${azurehoundVersion}/azurehound_v${azurehoundVersion}_${name}.zip";
      inherit hash;
    };
  }) azurehoundHashes;

  sharphoundSource = fetchurl {
    url = "https://github.com/SpecterOps/SharpHound/releases/download/v${sharphoundVersion}/sharphound_v${sharphoundVersion}_windows_x86.zip";
    hash = "sha256-4jOHCe6dSxHBeull3+wSGpeSfEUQsKMvekjlsKCCwWk=";
  };

  collectors = pipe azurehoundSources [
    (mapAttrsToList (_: x: "cp ${x} ${baseNameOf x.url}"))
    concatLines
    (
      copyAzurehoundZips:
      stdenv.mkDerivation {
        pname = "bloodhound-ce-collectors";
        inherit src version;

        nativeBuildInputs = [ p7zip ];

        installPhase = ''
          mkdir -p $out/{azure,sharp}hound

          ${copyAzurehoundZips}
          7z x 'azurehound_*.zip' '-oartifacts/*'
          (cd artifacts; 7z a -tzip -mx9 $out/azurehound/azurehound-${azurehoundVersion}.zip *)

          cp ${sharphoundSource} $out/sharphound/sharphound-${sharphoundVersion}.zip
          for i in $out/*/*.zip; do sha256sum "$i" > "$i.sha256"; done
        '';
      }
    )
  ];
in
buildGo127Module {
  inherit pname src version;

  nativeBuildInputs = [
    makeWrapper
  ];

  ldflags = [
    "-s"
    "-X github.com/specterops/bloodhound/cmd/api/src/version.majorVersion=${major version}"
    "-X github.com/specterops/bloodhound/cmd/api/src/version.minorVersion=${minor version}"
    "-X github.com/specterops/bloodhound/cmd/api/src/version.patchVersion=${patch version}"
  ];

  subPackages = [
    "cmd/api/src/cmd/bhapi"
  ];

  vendorHash = "sha256-jqOngFWdUXCwnLd4wGTx4qjh6Thd1L6Kg3DEiROK/OY=";

  overrideModAttrs = {
    preBuild = ""; # go modules shouldn't depend on frontend
  };

  preBuild = ''
    rm -rf            cmd/api/src/api/static/assets
    cp -r ${frontend} cmd/api/src/api/static/assets
  '';

  postInstall = ''
    mv $out/bin/{bhapi,bloodhound-ce}

    wrapProgram $out/bin/bloodhound-ce \
      --set BHE_COLLECTORS_BASE_PATH ${collectors}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = azurehoundSources // {
    inherit
      azurehoundVersion
      sharphoundVersion
      sharphoundSource
      collectors
      frontend
      ;

    updateScript = ./update.sh;
  };

  meta = {
    description = "Six Degrees of Domain Admin";
    homepage = "https://github.com/SpecterOps/BloodHound";
    changelog = "https://github.com/SpecterOps/BloodHound/releases/tag/v${version}";
    downloadPage = "https://github.com/SpecterOps/BloodHound/releases";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ eleonora ];
    mainProgram = "bloodhound-ce";
  };
}
