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
  pname = "gearlynx";
  version = "1.2.43";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Gearlynx";
    tag = finalAttrs.version;
    hash = "sha256-38g8CEDfqtMZeqWIWW0GMCUiZbWktFyZ57Bq+s14vQ4=";
  };

  postPatch = ''
    substituteInPlace platforms/linux/debian/gearlynx.desktop \
      --replace-fail /usr/games/gearlynx gearlynx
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
    install -Dm755 platforms/linux/gearlynx -t $out/lib/gearlynx
    install -Dm644 platforms/shared/gamecontrollerdb.txt -t $out/lib/gearlynx
    cp -r platforms/shared/desktop/shaders $out/lib/gearlynx/
    mkdir -p $out/lib/gearlynx/mcp $out/bin
    cp -r platforms/shared/desktop/mcp/resources $out/lib/gearlynx/mcp/
    ln -s ../lib/gearlynx/gearlynx $out/bin/gearlynx

    install -Dm644 platforms/linux/debian/gearlynx.desktop -t $out/share/applications
    install -Dm644 platforms/linux/debian/gearlynx.xml -t $out/share/mime/packages
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 platforms/shared/desktop/icons/gearlynx-$size.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/gearlynx.png
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    make "''${makeFlags[@]}" bundle
    mkdir -p $out/Applications
    cp -r platforms/macos/Gearlynx.app $out/Applications/
    makeWrapper $out/Applications/Gearlynx.app/Contents/MacOS/gearlynx $out/bin/gearlynx
  ''
  + ''
    installManPage platforms/linux/debian/gearlynx.6

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Atari Lynx emulator and debugger";
    homepage = "https://github.com/drhelius/Gearlynx";
    changelog = "https://github.com/drhelius/Gearlynx/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "gearlynx";
    mainDarwinApp = "Gearlynx.app";
  };
})
