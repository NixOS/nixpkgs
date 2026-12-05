{
  appimageTools,
  fetchurl,
  lib,
  makeWrapper,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "lunarclient";
  version = "3.8.4";

  src = fetchurl {
    url = "https://launcher-releases.lunarclientprod.com/master/6e18b5a4f4ebbd4c7ecff572f1700cedce1f248bcb157adce5ec49be9e081a23/Lunar%20Client-3.8.4-ow.AppImage";
    hash = "sha512-x44sy/NyuWfL8/HAgY5D1u1BTuK12Yga6m76kJ7kz6z2C2oJPAJWsfRa0eZ0CCMBsl3jJl1Ly5gaUl28Y994KA==";
  };

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    wrapProgram $out/bin/lunarclient \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
    install -Dm444 ${finalAttrs.contents}/lunarclient.desktop -t $out/share/applications/
    install -Dm444 ${finalAttrs.contents}/lunarclient.png -t $out/share/icons
    substituteInPlace $out/share/applications/lunarclient.desktop \
      --replace-fail 'Exec=AppRun %U' 'Exec=lunarclient %U'
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Free Minecraft client with mods, cosmetics, and performance boost";
    homepage = "https://www.lunarclient.com/";
    license = lib.licenses.unfree;
    mainProgram = "lunarclient";
    maintainers = with lib.maintainers; [
      Technical27
      surfaceflinger
    ];
    platforms = [ "x86_64-linux" ];
  };
})
