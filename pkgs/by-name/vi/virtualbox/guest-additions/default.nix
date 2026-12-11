{
  stdenv,
  kernel,
  callPackage,
  coreutils,
  lib,
  dbus,
  kmod,
  libxt,
  libxrandr,
  libxmu,
  libxfixes,
  libxext,
  libxcursor,
  zlib,
  patchelf,
  makeWrapper,
  wayland,
  libx11,
  kernelModuleMakeFlags,
}:
let
<<<<<<< HEAD
<<<<<<< HEAD
  virtualboxVersion = "7.2.22";
  virtualboxSubVersion = "";
  virtualboxSha256 = "440a2b3eeb46e7e992961b70ef24f43e95b3c99fa2ab30aac20b963ef9e91ad7";
=======
<<<<<<< HEAD
  virtualboxVersion = "7.2.22";
  virtualboxSubVersion = "";
  virtualboxSha256 = "440a2b3eeb46e7e992961b70ef24f43e95b3c99fa2ab30aac20b963ef9e91ad7";
=======
  virtualboxVersion = "7.2.24";
  virtualboxSubVersion = "";
  virtualboxSha256 = "5edaf2571f419052470d2884ec38896867300b6314b2acf752591854c07c82d8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  virtualboxVersion = "7.2.24";
  virtualboxSubVersion = "";
  virtualboxSha256 = "5edaf2571f419052470d2884ec38896867300b6314b2acf752591854c07c82d8";
=======
  virtualboxVersion = "7.2.22";
  virtualboxSubVersion = "";
  virtualboxSha256 = "440a2b3eeb46e7e992961b70ef24f43e95b3c99fa2ab30aac20b963ef9e91ad7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  platform =
    if stdenv.hostPlatform.isAarch64 then
      "arm64"
    else if stdenv.hostPlatform.is32bit then
      "x86"
    else
      "amd64";

  virtualBoxNixGuestAdditionsBuilder = callPackage ./builder.nix {
    inherit
      virtualboxVersion
      virtualboxSubVersion
      virtualboxSha256
      platform
      ;
  };

  # Specifies how to patch binaries to make sure that libraries loaded using
  # dlopen are found. We grep binaries for specific library names and patch
  # RUNPATH in matching binaries to contain the needed library paths.
  dlopenLibs = [
    {
      name = "libdbus-1.so";
      pkg = dbus;
    }
    {
      name = "libXfixes.so";
      pkg = libxfixes;
    }
    {
      name = "libXrandr.so";
      pkg = libxrandr;
    }
    {
      name = "libwayland-client.so";
      pkg = wayland;
    }
    {
      name = "libX11.so";
      pkg = libx11;
    }
    {
      name = "libXt.so";
      pkg = libxt;
    }
  ];
in
stdenv.mkDerivation {
  pname = "VirtualBox-GuestAdditions";
  version = "${virtualboxVersion}${virtualboxSubVersion}-${kernel.version}";

  src = "${virtualBoxNixGuestAdditionsBuilder}/VBoxGuestAdditions-${platform}.tar.bz2";
  sourceRoot = ".";

  hardeningDisable = [ "pic" ];

  env = {
    NIX_CFLAGS_COMPILE = toString [
      "-Wno-error=incompatible-pointer-types"
      "-Wno-error=implicit-function-declaration"
    ];

    KERN_DIR = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
    KERN_INCL = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/source/include";
  };

  nativeBuildInputs = [
    patchelf
    makeWrapper
    virtualBoxNixGuestAdditionsBuilder
    kmod
  ]
  ++ kernel.moduleBuildDependencies;

  # https://github.com/VirtualBox/virtualbox/issues/812
  postPatch = ''
    substituteInPlace ./src/vboxguest-${virtualboxVersion}_NixOS/vboxvideo/vbox_fb.c \
      --replace-fail "RTLNX_VER_MIN(6,19,0) || RTLNX_VER_RANGE(6,12,103, 6,13,0)" \
      "RTLNX_VER_MIN(6,19,0) || RTLNX_VER_RANGE(6,12,103, 6,13,0) || RTLNX_VER_RANGE(6,6,152, 6,6,999) || RTLNX_VER_RANGE(6,18,44, 6,18,999)"

    sed -i '0,/RTLNX_VER_MIN(6,19,0)/s//RTLNX_VER_MIN(6,19,0) || RTLNX_VER_RANGE(6,12,112, 6,12,999) || RTLNX_VER_RANGE(6,18,55, 6,18,999)/' ./src/vboxguest-${virtualboxVersion}_NixOS/vboxvideo/vbox_main.c
  '';

  buildPhase = ''
    runHook preBuild

    # Build kernel modules.
    cd src/vboxguest-${virtualboxVersion}_NixOS
    # Run just make first. If we only did make install, we get symbol warnings during build.
    make $makeFlags
    cd ../..

    # Change the interpreter for various binaries
    for i in sbin/VBoxService bin/{VBoxClient,VBoxControl,VBoxDRMClient} other/mount.vboxsf; do
        patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} $i
        patchelf --set-rpath ${
          lib.makeLibraryPath [
            stdenv.cc.cc
            stdenv.cc.libc
            zlib
            libx11
            libxt
            libxext
            libxmu
            libxfixes
            libxcursor
          ]
        } $i
    done

    runHook postBuild
  '';

  makeFlags = kernelModuleMakeFlags ++ [
    "INSTALL_MOD_PATH=$(out)"
    "DEPMOD=${coreutils}/bin/true"
    "VBOX_ALLOW_MODULE_SIGNING=1"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin

    # Install kernel modules.
    cd src/vboxguest-${virtualboxVersion}_NixOS
    make $makeFlags install KBUILD_EXTRA_SYMBOLS=$PWD/vboxsf/Module.symvers
    cd ../..

    # Install binaries
    install -D -m 755 other/mount.vboxsf $out/bin/mount.vboxsf
    install -D -m 755 sbin/VBoxService $out/bin/VBoxService

    install -m 755 bin/VBoxClient $out/bin
    install -m 755 bin/VBoxControl $out/bin
    install -m 755 bin/VBoxDRMClient $out/bin


    # Don't install VBoxOGL for now
    # It seems to be broken upstream too, and fixing it is far down the priority list:
    # https://www.virtualbox.org/pipermail/vbox-dev/2017-June/014561.html
    # Additionally, 3d support seems to rely on VBoxOGL.so being symlinked from
    # libGL.so (which we can't), and Oracle doesn't plan on supporting libglvnd
    # either. (#18457)

    mkdir -p $out/etc/depmod.d
    for mod in $out/lib/modules/*/misc/*; do
      echo "override $(modinfo -F name "$mod") * misc" >> $out/etc/depmod.d/vbox.conf
    done

    runHook postInstall
  '';

  # Stripping breaks these binaries for some reason.
  dontStrip = true;

  # Patch RUNPATH according to dlopenLibs (see the comment there).
  postFixup = lib.concatMapStrings (library: ''
    for i in $(grep -F ${lib.escapeShellArg library.name} -l -r $out/{lib,bin}); do
      origRpath=$(patchelf --print-rpath "$i")
      patchelf --set-rpath "$origRpath:${lib.makeLibraryPath [ library.pkg ]}" "$i"
    done
  '') dlopenLibs;

  meta = {
    description = "Guest additions for VirtualBox";
    longDescription = ''
      Various add-ons which makes NixOS work better as guest OS inside VirtualBox.
      This add-on provides support for dynamic resizing of the virtual display, shared
      host/guest clipboard support.
    '';
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    license = lib.licenses.gpl3Only;
    maintainers = [
      lib.maintainers.friedrichaltheide
    ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
      "aarch64-linux"
    ];
    broken = stdenv.hostPlatform.is32bit && (kernel.kernelAtLeast "5.10");
  };
}
