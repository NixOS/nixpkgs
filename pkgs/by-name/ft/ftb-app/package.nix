{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  nix-update-script,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "ftb-app";
  version = "1.30.2";

  src =
    let
      src' =
        {
          aarch64-linux = {
            url = "https://piston.feed-the-beast.com/app/ftb-app-linux-${finalAttrs.version}-arm64.AppImage";
            hash = "sha256-1Hb2Db57hDdysOFtPfZ0V6HTuIQ6Ozf5IyBfx9/rZd4=";
          };
          x86_64-linux = {
            url = "https://piston.feed-the-beast.com/app/ftb-app-linux-${finalAttrs.version}-x86_64.AppImage";
            hash = "sha256-WNNQCslo37hhtuijDTpDm3fiaeIfvrJ9eUUWK11iA3E=";
          };
        }
        .${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
    in
    fetchurl src';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Feed the Beast desktop app";
    homepage = "https://www.feed-the-beast.com/ftb-app";
    changelog = "https://www.feed-the-beast.com/ftb-app/changes#${finalAttrs.version}";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ nagymathev ];
    mainProgram = "ftb-app"; # This might need a change for darwin
    platforms = with lib.platforms; linux;
  };

  extraInstallCommands = ''
    for size in 16x16 32x32 48x48 64x64 128x128 256x256 512x512; do
      install -Dm644 ${finalAttrs.contents}/usr/share/icons/hicolor/$size/apps/ftb-app.png \
        $out/share/icons/hicolor/$size/apps/ftb-app.png
    done

    install -Dm644 ${finalAttrs.contents}/ftb-app.desktop \
      $out/share/applications/ftb-app.desktop
    substituteInPlace $out/share/applications/ftb-app.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=ftb-app'
  '';
})
