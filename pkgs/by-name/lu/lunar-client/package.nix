{
  appimageTools,
  fetchurl,
  lib,
  makeWrapper,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "lunarclient";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "3.8.2";

  src = fetchurl {
    url = "https://launcher-releases.lunarclientprod.com/master/6e18b5a4f4ebbd4c7ecff572f1700cedce1f248bcb157adce5ec49be9e081a23/Lunar%20Client-3.8.2-ow.AppImage";
    hash = "sha512-C3sYwSo0sij9p2WZnDB9JoH3ZmCTH1IJKasjtHXNfeDYjWyCKWIsq1oppRJ/0OJE9eOMyVAM7r0WJ8amncdR8Q==";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "3.8.4";

  src = fetchurl {
    url = "https://launcher-releases.lunarclientprod.com/master/6e18b5a4f4ebbd4c7ecff572f1700cedce1f248bcb157adce5ec49be9e081a23/Lunar%20Client-3.8.4-ow.AppImage";
    hash = "sha512-x44sy/NyuWfL8/HAgY5D1u1BTuK12Yga6m76kJ7kz6z2C2oJPAJWsfRa0eZ0CCMBsl3jJl1Ly5gaUl28Y994KA==";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "3.8.2";

  src = fetchurl {
    url = "https://launcher-releases.lunarclientprod.com/master/6e18b5a4f4ebbd4c7ecff572f1700cedce1f248bcb157adce5ec49be9e081a23/Lunar%20Client-3.8.2-ow.AppImage";
    hash = "sha512-C3sYwSo0sij9p2WZnDB9JoH3ZmCTH1IJKasjtHXNfeDYjWyCKWIsq1oppRJ/0OJE9eOMyVAM7r0WJ8amncdR8Q==";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      Technical27
=======
<<<<<<< HEAD
      Technical27
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      Technical27
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      surfaceflinger
    ];
    platforms = [ "x86_64-linux" ];
  };
})
