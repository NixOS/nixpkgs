{
  lib,
  stdenv,
  requireFile,
  bubblewrap,
  fakeroot,
  unixtools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pixinsight";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.9.6-20261119";
=======
<<<<<<< HEAD
  version = "1.9.6-20261119";
=======
  version = "1.9.6-20261207";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.9.6-20261207";
=======
  version = "1.9.6-20261119";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = requireFile {
    name = "PI-linux-x64-gpu-${finalAttrs.version}-c.tar.xz";
    url = "http://pixinsight.com";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ObpOms9uXwyC2ANZADEZ6kCWoHdgySfwkqdAUwTmmOA=";
=======
<<<<<<< HEAD
    hash = "sha256-ObpOms9uXwyC2ANZADEZ6kCWoHdgySfwkqdAUwTmmOA=";
=======
    hash = "sha256-QFJloNE3LIgO372AxmCXYtxldXsT7ULR/pbtRrkuu1w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-QFJloNE3LIgO372AxmCXYtxldXsT7ULR/pbtRrkuu1w=";
=======
    hash = "sha256-ObpOms9uXwyC2ANZADEZ6kCWoHdgySfwkqdAUwTmmOA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    bubblewrap
    fakeroot
    unixtools.script
  ];

  sourceRoot = ".";

  # Patch installer binary with correct interpreter and rpath
  postPatch = ''
    patchelf ./installer \
      --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
      --set-rpath ${lib.getLib stdenv.cc.cc}/lib
  '';

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Prepare output directories
    mkdir -p $out/opt
    mkdir -p $out/share/{applications,mime/packages}
    for i in 16 24 32 48 64 128 256 512; do
      mkdir -p $out/share/icons/hicolor/"$i"x"$i"/apps
    done
    mkdir -p $out/share/icons/hicolor/scalable/apps

    # Install using proper bind-mounts
    bwrap \
      --bind /build /build \
      --bind $out/opt /opt \
      --bind /nix /nix \
      --dev /dev \
      fakeroot script -ec "./installer \
        --yes \
        --install-desktop-dir=$out/share/applications \
        --install-mime-dir=$out/share/mime \
        --install-icons-dir=$out/share/icons/hicolor \
        --no-bin-launcher"

    runHook postInstall
  '';

  postFixup = ''
    # Patch desktop entry for downstream compatibility
    substituteInPlace $out/share/applications/PixInsight.desktop \
      --replace-fail "Exec=/opt/PixInsight/bin/PixInsight.sh" "Exec=pixinsight"
  '';

  meta = {
    description = "Scientific image processing program for astrophotography";
    homepage = "https://pixinsight.com/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      sheepforce
      kulczwoj
    ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    hydraPlatforms = [ ];
  };
})
