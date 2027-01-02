{
  lib,
  stdenv,
  fetchFromGitHub,
  curl,
  pkg-config,
  wrapGAppsHook3,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "sgdboop";
  version = "1.4.4";

  src = fetchFromGitHub {
    owner = "SteamGridDB";
    repo = "SGDBoop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OO4DXZlmCMaVl+z24Xy7BHVKc36QkWxVzilkNnAXkUA=";
  };

  # https://github.com/llvm/llvm-project/issues/257354
  env.LDFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-mllvm -aarch64-code-layout-opt-enable=fcmp-fcsel";
  # can't and don't have to build for x86_64-darwin
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace Makefile --replace-fail "-arch arm64 -arch x86_64" "-arch arm64"
  '';

  installPhase =
    if stdenv.hostPlatform.isLinux then
      ''
        runHook preInstall

        install -Dm755 SGDBoop \
          $out/bin/SGDBoop

        install -Dm644 res/linux/com.steamgriddb.SGDBoop.desktop \
          $out/share/applications/com.steamgriddb.SGDBoop.desktop

        install -Dm444 res/com.steamgriddb.SGDBoop.svg \
          $out/share/icons/hicolor/scalable/apps/com.steamgriddb.SGDBoop.svg

        runHook postInstall
      ''
    else
      ''
        runHook preInstall

        mkdir -p $out/Applications $out/bin

        cp -R SGDBoop.app \
          $out/Applications

        ln -s $out/Applications/SGDBoop.app/Contents/MacOS/SGDBoop \
          $out/bin/SGDBoop

        runHook postInstall
      '';

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    curl
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Applying custom artwork to Steam, using SteamGridDB";
    homepage = "https://github.com/SteamGridDB/SGDBoop/";
    license = lib.licenses.zlib;
    maintainers = with lib.maintainers; [
      saturn745
      fazzi
    ];
    mainProgram = "SGDBoop";
    mainDarwinApp = "SGDBoop.app";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
