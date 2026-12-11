{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  makeWrapper,
  buildFHSEnv,
  extraPkgs ? pkgs: [ ],
  extraLibs ? pkgs: [ ],
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unityhub";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "3.22.6";

  src = fetchurl {
    url = "https://hub-dist.unity3d.com/artifactory/hub-debian-prod-local/pool/main/u/unity/unityhub_amd64/UnityHubSetup-${finalAttrs.version}-amd64.deb";
    hash = "sha256-8Ws0QcalBiJF7vSQQVECtl0gNMSRZY8LVLlsu6CB92g=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "4.0.2";

  src = fetchurl {
    url = "https://hub-dist.unity3d.com/artifactory/hub-debian-prod-local/pool/main/u/unity/unityhub_amd64/UnityHubSetup-${finalAttrs.version}-amd64.deb";
    hash = "sha256-znhNgMzlEXs4fJYxDTMiMnpU1eb8TbocGHTxedNBCCw=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "3.22.6";

  src = fetchurl {
    url = "https://hub-dist.unity3d.com/artifactory/hub-debian-prod-local/pool/main/u/unity/unityhub_amd64/UnityHubSetup-${finalAttrs.version}-amd64.deb";
    hash = "sha256-8Ws0QcalBiJF7vSQQVECtl0gNMSRZY8LVLlsu6CB92g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    dpkg
    makeWrapper
  ];

  fhsEnv = buildFHSEnv {
    pname = "unityhub-fhs-env";
    inherit (finalAttrs) version;
    runScript = "";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Hub registers /proc/self/exe as the unityhub:// handler; make that the wrapper
    extraBwrapArgs = [
      ''''${UNITYHUB_FHS_REAL_EXE:+--ro-bind "$UNITYHUB_FHS_REAL_EXE" "$UNITYHUB_FHS_WRAPPER_EXE"}''
    ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    targetPkgs =
      pkgs:
      with pkgs;
      [
        # Unity Hub binary dependencies
        libxrandr
        xdg-utils
        p7zip
        unzip

        # GTK filepicker
        gsettings-desktop-schemas
        hicolor-icon-theme

        # Bug Reporter dependencies
        fontconfig
        freetype
        lsb-release
      ]
      ++ extraPkgs pkgs;

    multiPkgs =
      pkgs:
      with pkgs;
      [
        # Unity Hub ldd dependencies
        cups
        gtk3
        expat
        libxkbcommon
        lttng-ust_2_12
        krb5
        alsa-lib
        nss
        libdrm
        libgbm
        nspr
        atk
        dbus
        at-spi2-core
        pango
        libxcomposite
        libxext
        libxdamage
        libxfixes
        libxcb
        libxshmfence
        libxscrnsaver
        libxtst

        # Unity Hub additional dependencies
        libva
        openssl
        cairo
        libnotify
        libuuid
        libsecret
        udev
        libappindicator
        wayland
        cpio
        icu
        libpulseaudio

        # Unity Editor dependencies
        libglvnd # provides ligbl
        libx11
        libxcursor
        glib
        gdk-pixbuf
        libxml2_13
        zlib
        clang
        git # for git-based packages in unity package manager

        # Unity Editor 6000 specific dependencies
        harfbuzz
        vulkan-loader

        # Unity Bug Reporter specific dependencies
        libice
        libsm

        # Fonts used by built-in and third party editor tools
        corefonts
        dejavu_fonts
        liberation_ttf
      ]
      ++ extraLibs pkgs;
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mkdir -p $out
    mv usr/lib/ $out/opt/
    mv usr/share/ $out

    # `/opt/unityhub/unityhub` is a shell wrapper that runs `/opt/unityhub/unityhub-bin`
    # which we don't need and overwrite with our own wrapper that uses the fhs env.
    makeWrapper ${finalAttrs.fhsEnv}/bin/unityhub-fhs-env $out/opt/unityhub/unityhub \
      --add-flags $out/opt/unityhub/unityhub-bin \
      --argv0 unityhub

    mkdir -p $out/bin
    ln -s $out/opt/unityhub/unityhub $out/bin/unityhub

    # This file is used by auto updater to determine whether this install is
    # a .deb, .rpm, etc. Remove this to disable the auto updater, which auto
    # downloads the update, in addition to being useless.
    rm $out/opt/unityhub/resources/package-type
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mkdir -p $out/opt $out/bin
    mv usr/lib/unityhub $out/opt/
    mv usr/share/ $out

    # Unity Hub 4 is a native (GPUI) binary rather than an Electron app.
    # Move the real binaries aside and replace them with wrappers that run
    # them inside the FHS env (the editors it launches need it too).
    for bin in unityhub unity; do
      mv $out/opt/unityhub/$bin $out/opt/unityhub/.$bin-unwrapped
      makeWrapper ${finalAttrs.fhsEnv}/bin/unityhub-fhs-env $out/opt/unityhub/$bin \
        --set UNITYHUB_FHS_REAL_EXE $out/opt/unityhub/.$bin-unwrapped \
        --set UNITYHUB_FHS_WRAPPER_EXE $out/opt/unityhub/$bin \
        --add-flags $out/opt/unityhub/$bin \
        --argv0 $bin
      ln -s $out/opt/unityhub/$bin $out/bin/$bin
    done
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    mkdir -p $out
    mv usr/lib/ $out/opt/
    mv usr/share/ $out

    # `/opt/unityhub/unityhub` is a shell wrapper that runs `/opt/unityhub/unityhub-bin`
    # which we don't need and overwrite with our own wrapper that uses the fhs env.
    makeWrapper ${finalAttrs.fhsEnv}/bin/unityhub-fhs-env $out/opt/unityhub/unityhub \
      --add-flags $out/opt/unityhub/unityhub-bin \
      --argv0 unityhub

    mkdir -p $out/bin
    ln -s $out/opt/unityhub/unityhub $out/bin/unityhub

    # This file is used by auto updater to determine whether this install is
    # a .deb, .rpm, etc. Remove this to disable the auto updater, which auto
    # downloads the update, in addition to being useless.
    rm $out/opt/unityhub/resources/package-type
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Official Unity3D app to download and manage Unity Projects and installations";
    homepage = "https://unity.com/";
    downloadPage = "https://unity.com/unity-hub";
    changelog = "https://unity.com/unity-hub/release-notes#${finalAttrs.version}";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ huantian ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
