{
  lib,
  stdenv,
  fetchFromGitHub,
  buildNpmPackage,
  electron,
  python3,
  xcodebuild,
}:
buildNpmPackage (finalAttrs: {
  pname = "dopamine";
  version = "3.0.13";

  src = fetchFromGitHub {
    owner = "digimezzo";
    repo = "dopamine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3Llxe2UXJip+5Y/tziUFtQU8l/yOubUcyHE/uhaVnKI=";
  };

  npmDepsHash = "sha256-XIHLdFP0szu76/0HdLhY+dDBdm1druDfX4db2zwKqQI=";

  nativeBuildInputs = [
    (python3.withPackages (ps: with ps; [ distutils ]))
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ xcodebuild ];

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  preBuild = ''
    # build better-sqlite3 against electron headers
    export npm_config_nodedir="${electron.headers}"
    npm run build-release --prefix node_modules/better-sqlite3

    # reduce better-sqlite3 size
    pushd node_modules/better-sqlite3
    rm -rf prebuilds src deps build/{deps,Release/{.deps,obj,obj.target,test_extension.node}}
    popd
  '';

  buildPhase = ''
    runHook preBuild

    npm run build:prod -- --progress=false

    # otherwise angular uses up ~150MB space
    rm -rf .angular

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      cp -r ${electron.dist}/Electron.app ./
      find ./Electron.app -name 'Info.plist' -exec chmod +rw {} \;
    ''}

    npm exec electron-builder -- \
      --dir \
      -c.npmRebuild=false \
      -c.electronDist=${if stdenv.hostPlatform.isDarwin then "./" else electron.dist} \
      -c.electronVersion=${electron.version} \
      -c.extraMetadata.version=v${finalAttrs.version} \
      ${lib.optionalString stdenv.hostPlatform.isDarwin "-c.mac.identity=null"} \
      --config electron-builder.config.js

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    ${
      if stdenv.hostPlatform.isDarwin then
        ''
          mkdir -p $out/{Applications,bin}
          cp -r release/mac*/Dopamine.app $out/Applications
          makeWrapper $out/Applications/Dopamine.app/Contents/MacOS/Dopamine $out/bin/dopamine
        ''
      else
        ''
          mkdir -p $out/share/dopamine
          cp -r release/linux*unpacked/{locales,resources{,.pak}} $out/share/dopamine

          makeWrapper ${lib.getExe electron} $out/bin/dopamine \
            --add-flags $out/share/dopamine/resources/app.asar \
            --inherit-argv0

          for size in 16 24 32 48 64 96 128 256 512; do
            install -Dm644 "build/icons/"$size"x"$size".png" "$out/share/icons/hicolor/"$size"x"$size"/apps/dopamine.png"
          done

          install -Dm644 deployment/AUR/Dopamine.desktop $out/share/applications/dopamine.desktop
        ''
    }

    runHook postInstall
  '';

  meta = {
    changelog = "https://github.com/digimezzo/dopamine/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Audio player that keeps it simple";
    homepage = "https://github.com/digimezzo/dopamine";
    license = lib.licenses.gpl3Only;
    mainProgram = "dopamine";
    maintainers = with lib.maintainers; [
      Guanran928
      ern775
    ];
    platforms = lib.platforms.all;
  };
})
