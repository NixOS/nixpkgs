{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  buildNpmPackage,
  makeBinaryWrapper,
  desktopToDarwinBundle,
  dpkg,
  asar,
  electron,
  darwin,
  removeReferencesTo,
  xcbuild,
  tor,
  xray,
  obfs4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "z-library-desktop";
  version = "3.3.2";

  src = fetchurl {
    url = "https://web.archive.org/web/20261205043345/https://s3proxy-alp.cdn-zlib.sk/swfs_second_public_files/soft/desktop/Z-Library_3.3.2_amd64.deb";
    hash = "sha256-YvA9RvRbsbmrq0W6fiqAbI/HlAqzIDLADCMW8KiPtCg=";
  };

  nativeBuildInputs = [
    dpkg
    makeBinaryWrapper
    asar
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    desktopToDarwinBundle
  ];

  buildPhase = ''
    runHook preBuild

    pushd opt/Z-Library/resources
    asar e app.asar app
    rm app.asar
    popd

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    phome=$out/opt/Z-Library
    mkdir -p $phome/resources
    cp -r opt/Z-Library/resources/app $phome/resources
    app=$phome/resources/app
    cp opt/Z-Library/resources/zstd.dict $app
    cp ${finalAttrs.passthru.zstd-napi}/binding.node $app/node_modules/zstd-napi/build/Release/binding.node

    rm -rf $app/dist-electron/{configs,tor,xray}

    # Looks for bundled binaries under process.resourcesPath,
    # which is not correct if we are not using upstream bundled Electron.
    substituteInPlace $app/dist-electron/main.js \
      --replace-fail 'path.join(process.resourcesPath, "proxies"' \
      'path.join(app.getAppPath(), "proxies"' \
      --replace-fail 'LD_PRELOAD: path.join(dirname, "./linux-64/libevent-2.1.so.7"),' \
      '...process.env,' \
      --replace-fail 'dirname = path.join(process.resourcesPath);' \
      'dirname = app.getAppPath();'

    mkdir -p $app/proxies/{torProxy/configs,xray-proxy/xray}
    cp {opt/Z-Library/resources,$app}/proxies/torProxy/configs/torrc_template
    cp -r {opt/Z-Library/resources,$app}/proxies/xray-proxy/xray/configs
    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      # tor and xray binaries are searched in fixed dirs
      # on darwin the app always raises error; upstream distribution for macOS does not support Tor anyway
      mkdir -p $app/proxies/{torProxy/linux-64/pluggable_transports,xray-proxy/xray/linux-64}
      ln -s ${lib.getExe tor} $app/proxies/torProxy/linux-64/tor
      ln -s ${lib.getExe obfs4} $app/proxies/torProxy/linux-64/pluggable_transports/lyrebird
      ln -s ${lib.getExe xray} $app/proxies/xray-proxy/xray/linux-64/xray
    ''}

    makeWrapper ${lib.getExe electron} $out/bin/Z-Library \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --add-flags $app \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --inherit-argv0

    cp -r usr/* $out
    substituteInPlace $out/share/applications/Z-Library.desktop \
      --replace-fail "/opt/Z-Library/Z-Library" "Z-Library"

    runHook postInstall
  '';

  passthru = {
    zstd-napi = buildNpmPackage (zstdAttrs: {
      pname = "zstd-napi";
      version = "0.0.13"; # node_modules/zstd-napi/package.json in the desktop app's resources/app.asar

      src = fetchFromGitHub {
        owner = "drakedevel";
        repo = "zstd-napi";
        tag = "v${zstdAttrs.version}";
        fetchSubmodules = true;
        hash = "sha256-u3iQkZV5pYG8lGzc4xNmxT0gXEGyGCBEPQeqS3KnjmM=";
      };

      npmDepsHash = "sha256-5rojEOGujwSGJ60gCZP8VGMMAqiF7srV99oUSwkACYw=";

      nativeBuildInputs = [
        removeReferencesTo
      ]
      ++ lib.optional stdenv.hostPlatform.isDarwin xcbuild;

      env.ZSTD_NAPI_ENABLE_GCOV = "0";

      # Build native code in the build phase, after selecting Electron's headers.
      npmRebuildFlags = [ "--ignore-scripts" ];

      preBuild = ''
        export npm_config_nodedir=${electron.headers}
      '';

      installPhase = ''
        runHook preInstall

        install -Dm755 build/Release/binding.node $out/binding.node

        runHook postInstall
      '';

      postFixup = ''
        remove-references-to -t ${electron.headers} $out/binding.node
      '';

      meta.license = lib.licenses.asl20;
    });

    # nixpkgs-update: no auto update
    # download page is guarded behind JS challenge lately
    updateScript = ./update.rb;
  };

  meta = {
    homepage = "https://z-library.sk";
    downloadPage = "https://library-access.sk";
    description = "Client for the online library Z-Library";
    license = lib.licenses.unfree; # Maintainers on AUR emailed the dev to confirm: https://pastebin.com/ss4Nr8pW
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    sourceProvenance = with lib.sourceTypes; [ obfuscatedCode ];
    mainProgram = "Z-Library";
  };
})
