{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  cups,
  gtk3,
  libgbm,
  libcap_ng,
  libsecret,
  libseccomp,
  libxkbcommon,
  nss,
  libGL,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxcb,
  pipewire,
  systemd,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "claude-desktop";
  version = "20.3155.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_20.3155.1_amd64.deb";
    hash = "sha256-tBgsN6OKmKSLSODVePSlr5fsaZT53FkKNIfuDsQnaoI=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper

  ];
  buildInputs = [
    alsa-lib
    at-spi2-atk
    cups
    gtk3
    libgbm
    libcap_ng
    libsecret
    libseccomp
    libxkbcommon
    nss
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxcb
    pipewire
  ];
  runtimeDependencies = [
    libGL
    (lib.getLib systemd)
  ];
  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions
    runHook postUnpack
  '';
  installPhase = ''
        runHook preInstall
            mkdir -p $out
    cp -r usr/. $out/
        wrapProgram $out/bin/claude-desktop \
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}"
      runHook postInstall
  '';
  meta = {
    description = "Desktop app for Claude";
    homepage = "https://claude.com/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "claude-desktop";
    maintainers = [ lib.maintainers.ihatemicroslop ];
  };
})
