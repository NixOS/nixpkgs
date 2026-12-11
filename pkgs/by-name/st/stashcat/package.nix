{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,

  # Required dependencies for autoPatchelfHook
  gtk3,
  libnotify,
  nss,
  libxscrnsaver,
  libxtst,
  xdg-utils,
  at-spi2-atk,
  libuuid,
  libsecret,
  libappindicator,
  libgbm,
  alsa-lib,
  libGL,
}:

stdenv.mkDerivation (finalAttrs: {

  pname = "stashcat";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "6.59.0";

  src = fetchurl {
    url = "http://deb.stashcat.com/repo01/dists/stashcat-dc/main/binary-amd64/stashcat-dc/${finalAttrs.pname}_${finalAttrs.version}_amd64.deb";
    hash = "sha512-ezOPPwJTDLLz81ddZg6Tft4ta3Jh1LQPZEAHz94oIDoc9fM9Tn5Qj3IAncvDKDXE5bEzKohWfhC1dEOZYGT8UQ==";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "6.60.1";

  src = fetchurl {
    url = "http://deb.stashcat.com/repo01/dists/stashcat-dc/main/binary-amd64/stashcat-dc/${finalAttrs.pname}_${finalAttrs.version}_amd64.deb";
    hash = "sha512-dphv9a0NdvMMpIKZsLUe9N8FKnYuRU0E/P5DdEmwDVvey9olLI+yYx/qUlxOSbgC4qCqSf+IBV7umkzRjSLikA==";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "6.59.0";

  src = fetchurl {
    url = "http://deb.stashcat.com/repo01/dists/stashcat-dc/main/binary-amd64/stashcat-dc/${finalAttrs.pname}_${finalAttrs.version}_amd64.deb";
    hash = "sha512-ezOPPwJTDLLz81ddZg6Tft4ta3Jh1LQPZEAHz94oIDoc9fM9Tn5Qj3IAncvDKDXE5bEzKohWfhC1dEOZYGT8UQ==";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    gtk3
    libnotify
    nss
    libxscrnsaver
    libxtst
    xdg-utils
    at-spi2-atk
    libuuid
    libsecret
    libappindicator
    libgbm
    alsa-lib
    libGL
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar --extract
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{share,opt,bin}
    cp -r usr/share/* $out/share/
    cp -r opt/* $out/opt/

    ln -s $out/opt/Stashcat/stashcat $out/bin/stashcat

    substituteInPlace $out/share/applications/stashcat.desktop \
      --replace-fail "Exec=/opt/Stashcat/stashcat %U" "Exec=$out/opt/Stashcat/stashcat %U"

    runHook postInstall
  '';

  passthru.updateScript = ./update.py;

  meta = {
    description = "Stashcat Desktop Messenger";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    homepage = "https://stashcat.com/";
    mainProgram = "stashcat";
    maintainers = with lib.maintainers; [
      _365tuwe
    ];
    platforms = [ "x86_64-linux" ];
  };
})
