{
  autoPatchelfHook,
  fetchzip,
  glib,
  lib,
  libxcb,
  microsoft-edge,
  nspr,
  nss,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "msedgedriver";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "158.0.4370.61";
=======
<<<<<<< HEAD
  version = "158.0.4370.61";
=======
  version = "159.0.4402.55";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "159.0.4402.55";
=======
  version = "158.0.4370.61";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src =
    let
      driverArch =
        {
          aarch64-darwin = "mac64_m1";
          x86_64-darwin = "mac64";
          x86_64-linux = "linux64";
        }
        .${stdenvNoCC.hostPlatform.system};
    in
    fetchzip {
      url = "https://msedgedriver.microsoft.com/${finalAttrs.version}/edgedriver_${driverArch}.zip";
      hash =
        {
<<<<<<< HEAD
<<<<<<< HEAD
          mac64_m1 = "sha256-QiTpM9XDvjfxXuaAQsFb4CaVpR4ItJXMCV1wF0DtwLA=";
          mac64 = "sha256-zwlP040Zpdw5xpKDPPGZbDRYqcb3drv0Q6qoRYC5P58=";
          linux64 = "sha256-CwiPbt/pE6S8AYAIKmc4llJO3mQ6ST/waaAVwkV7z1s=";
=======
<<<<<<< HEAD
          mac64_m1 = "sha256-QiTpM9XDvjfxXuaAQsFb4CaVpR4ItJXMCV1wF0DtwLA=";
          mac64 = "sha256-zwlP040Zpdw5xpKDPPGZbDRYqcb3drv0Q6qoRYC5P58=";
          linux64 = "sha256-CwiPbt/pE6S8AYAIKmc4llJO3mQ6ST/waaAVwkV7z1s=";
=======
          mac64_m1 = "sha256-iNeNxWsq5XuJzQJ5zQUcbMpH/d7KKTVXChanu5oSZEQ=";
          mac64 = "sha256-B0ol3RCXpcidq7fbgiWQGW0SzI/0I+4J5zzL7Lo+DlM=";
          linux64 = "sha256-8rd/cOBjDCJZEx7iLWMN3mWwhyfYCb8fF9gk80cpheA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
          mac64_m1 = "sha256-iNeNxWsq5XuJzQJ5zQUcbMpH/d7KKTVXChanu5oSZEQ=";
          mac64 = "sha256-B0ol3RCXpcidq7fbgiWQGW0SzI/0I+4J5zzL7Lo+DlM=";
          linux64 = "sha256-8rd/cOBjDCJZEx7iLWMN3mWwhyfYCb8fF9gk80cpheA=";
=======
          mac64_m1 = "sha256-QiTpM9XDvjfxXuaAQsFb4CaVpR4ItJXMCV1wF0DtwLA=";
          mac64 = "sha256-zwlP040Zpdw5xpKDPPGZbDRYqcb3drv0Q6qoRYC5P58=";
          linux64 = "sha256-CwiPbt/pE6S8AYAIKmc4llJO3mQ6ST/waaAVwkV7z1s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        }
        .${driverArch};
      stripRoot = false;
    };

  buildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [
    glib
    libxcb
    nspr
    nss
  ];

  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  installPhase = ''
    runHook preInstall

    install -D msedgedriver $out/bin/msedgedriver

    runHook postInstall
  '';

  meta = {
    homepage = "https://developer.microsoft.com/en-us/microsoft-edge/tools/webdriver";
    description = "WebDriver implementation that controls an Edge browser running on the local machine";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = microsoft-edge.meta.maintainers;
    platforms = lib.platforms.darwin ++ [
      "x86_64-linux"
    ];
    mainProgram = "msedgedriver";
  };
})
