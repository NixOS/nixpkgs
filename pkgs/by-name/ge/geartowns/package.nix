{
  lib,
  stdenv,
  fetchFromGitHub,
  alsa-lib,
  installShellFiles,
  libGL,
  makeBinaryWrapper,
  nix-update-script,
  pkg-config,
  sdl3,
  soundfont-generaluser-gs,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "geartowns";
  version = "1.0.16";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Geartowns";
    tag = finalAttrs.version;
    hash = "sha256-SgFvCubAoGYqddhv0za/x8Ct7idrMxEWioj5Ef+EAuE=";
  };

  postPatch = ''
    substituteInPlace platforms/linux/debian/geartowns.desktop \
      --replace-fail /usr/games/geartowns geartowns
    substituteInPlace platforms/shared/desktop/emu_synth.cpp \
      --replace-fail '"/usr/share", "soundfonts"' '"${soundfont-generaluser-gs}/share", "soundfonts"'
  '';

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeBinaryWrapper ];

  buildInputs = [
    sdl3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libGL
  ];

  makeFlags = [
    "-C"
    "platforms/${if stdenv.hostPlatform.isDarwin then "macos" else "linux"}"
    "CC=${stdenv.cc.targetPrefix}cc"
    "CXX=${stdenv.cc.targetPrefix}c++"
    "GIT_VERSION=${finalAttrs.version}"
  ];

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm755 platforms/linux/geartowns -t $out/lib/geartowns
    install -Dm644 platforms/shared/gamecontrollerdb.txt -t $out/lib/geartowns
    cp -r platforms/shared/desktop/shaders $out/lib/geartowns/
    mkdir -p $out/lib/geartowns/mcp $out/bin
    cp -r platforms/shared/desktop/mcp/resources $out/lib/geartowns/mcp/
    ln -s ../lib/geartowns/geartowns $out/bin/geartowns

    install -Dm644 platforms/linux/debian/geartowns.desktop -t $out/share/applications
    install -Dm644 platforms/linux/debian/geartowns.xml -t $out/share/mime/packages
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 platforms/shared/desktop/icons/geartowns-$size.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/geartowns.png
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    make "''${makeFlags[@]}" bundle
    mkdir -p $out/Applications
    cp -r platforms/macos/Geartowns.app $out/Applications/
    makeWrapper $out/Applications/Geartowns.app/Contents/MacOS/geartowns $out/bin/geartowns
  ''
  + ''
    installManPage platforms/linux/debian/geartowns.6

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "FM Towns emulator and debugger";
    homepage = "https://github.com/drhelius/Geartowns";
    changelog = "https://github.com/drhelius/Geartowns/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "geartowns";
    mainDarwinApp = "Geartowns.app";
  };
})
