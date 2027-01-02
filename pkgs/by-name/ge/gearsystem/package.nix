{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
  libGL,
  makeBinaryWrapper,
  nix-update-script,
  pkg-config,
  sdl3,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gearsystem";
  version = "3.9.28";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Gearsystem";
    tag = finalAttrs.version;
    hash = "sha256-VIOFtK6+UN070urnJ09+s1mcWyYviwf855h33ZB/NmY=";
  };

  postPatch = ''
    substituteInPlace platforms/linux/debian/gearsystem.desktop \
      --replace-fail /usr/games/gearsystem gearsystem
  '';

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeBinaryWrapper ];

  buildInputs = [ sdl3 ] ++ lib.optionals stdenv.hostPlatform.isLinux [ libGL ];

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
    install -Dm755 platforms/linux/gearsystem -t $out/lib/gearsystem
    install -Dm644 platforms/shared/gamecontrollerdb.txt -t $out/lib/gearsystem
    cp -r platforms/shared/desktop/shaders $out/lib/gearsystem/
    mkdir -p $out/lib/gearsystem/mcp $out/bin
    cp -r platforms/shared/desktop/mcp/resources $out/lib/gearsystem/mcp/
    ln -s ../lib/gearsystem/gearsystem $out/bin/gearsystem

    install -Dm644 platforms/linux/debian/gearsystem.desktop -t $out/share/applications
    install -Dm644 platforms/linux/debian/gearsystem.xml -t $out/share/mime/packages
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 platforms/shared/desktop/icons/gearsystem-$size.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/gearsystem.png
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    make "''${makeFlags[@]}" bundle
    mkdir -p $out/Applications
    cp -r platforms/macos/Gearsystem.app $out/Applications/
    makeWrapper $out/Applications/Gearsystem.app/Contents/MacOS/gearsystem $out/bin/gearsystem
  ''
  + ''
    installManPage platforms/linux/debian/gearsystem.6

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sega Master System, Game Gear and SG-1000 emulator and debugger";
    homepage = "https://github.com/drhelius/Gearsystem";
    changelog = "https://github.com/drhelius/Gearsystem/releases/tag/${finalAttrs.src.tag}";
    license =
      with lib.licenses;
      AND [
        gpl3Plus
        unfreeRedistributable
      ];
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "gearsystem";
    mainDarwinApp = "Gearsystem.app";
  };
})
