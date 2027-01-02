{
  stdenv,
  pkgsBuildHost,
  lib,
  buildPackages,
  pkgArches,
  makeSetupHook,
  pname,
  version,
  src,
  mingwGccs,
  monos,
  geckos,
  platforms,
  bison,
  flex,
  fontforge,
  gettext,
  llvm-mingw,
  makeBinaryWrapper,
  pkg-config,
  nixosTests,
  pnameSuffix ? "",
  patches,
  moltenvk,
  buildScript ? null,
  configureFlags ? [ ],
  mainProgram ? "wine",

  # Staging support
  useStaging ? false,
  autoconf,
  hexdump,
  perl,
  python3,
  gitMinimal,

  # Support flags
  gettextSupport ? false,
  fontconfigSupport ? false,
  alsaSupport ? false,
  gtkSupport ? false,
  openglSupport ? false,
  tlsSupport ? false,
  gstreamerSupport ? false,
  cupsSupport ? false,
  dbusSupport ? false,
  openclSupport ? false,
  cairoSupport ? false,
  odbcSupport ? false,
  netapiSupport ? false,
  cursesSupport ? false,
  vaSupport ? false,
  pcapSupport ? false,
  v4lSupport ? false,
  saneSupport ? false,
  gphoto2Support ? false,
  krb5Support ? false,
  pulseaudioSupport ? false,
  udevSupport ? false,
  xineramaSupport ? false,
  vulkanSupport ? false,
  sdlSupport ? false,
  usbSupport ? false,
  llvmSupport ? stdenv.hostPlatform.isAarch64,
  mingwSupport ? stdenv.hostPlatform.isAarch64,
  waylandSupport ? false,
  x11Support ? false,
  ffmpegSupport ? false,
  embedInstallers ? false,
  smartcardSupport ? false,
}:

let
  prevName = pname;
  prevConfigFlags = configureFlags;

  toBuildInputs = pkgArches: archPkgs: lib.concatLists (map archPkgs pkgArches);

  setupHookDarwin = makeSetupHook {
    name = "darwin-mingw-hook";
    substitutions = {
      darwinSuffixSalt = stdenv.cc.suffixSalt;
      mingwGccsSuffixSalts = map (gcc: gcc.suffixSalt) mingwGccs;
    };
    meta.license = lib.licenses.mit;
  } ./setup-hook-darwin.sh;

  # Building Wine with these flags isn't supported on Darwin. Using any of them will result in an evaluation failures
  # because they will put Darwin in `meta.badPlatforms`.
  badPlatforms =
    lib.optional (
      !mingwSupport
      || alsaSupport
      || cairoSupport
      || dbusSupport
      || fontconfigSupport
      || gtkSupport
      || netapiSupport
      || pulseaudioSupport
      || udevSupport
      || v4lSupport
      || vaSupport
      || waylandSupport
      || x11Support
      || xineramaSupport
    ) "x86_64-darwin"
    ++ lib.optional (!mingwSupport || !llvmSupport) "aarch64-linux";

  # Staging patches (from src.staging when useStaging is true)
  stagingPatches = src.staging or null;
in
assert
  useStaging
  ->
    stagingPatches != null
    && lib.versions.majorMinor version == lib.versions.majorMinor stagingPatches.version;
stdenv.mkDerivation (
  finalAttrs:
  lib.optionalAttrs (buildScript != null) { builder = buildScript; }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    postBuild = ''
      # The Wine preloader must _not_ be linked to any system libraries, but `NIX_LDFLAGS` will link
      # to libintl, libiconv, and CoreFoundation no matter what. Delete the one that was built and
      # rebuild it with empty NIX_LDFLAGS.
      for preloader in wine-preloader wine64-preloader; do
        rm loader/$preloader &> /dev/null \
        && ( echo "Relinking loader/$preloader"; make loader/$preloader NIX_LDFLAGS="" NIX_LDFLAGS_${stdenv.cc.suffixSalt}="" ) \
        || echo "loader/$preloader not built, skipping relink."
      done
    '';
  }
  // {
    inherit version src;

    pname = prevName + pnameSuffix;

    outputs = [ "out" "tools" ];

    # Fixes "Compiler cannot create executables" building wineWow with mingwSupport
    strictDeps = true;

    nativeBuildInputs =
      lib.optionals useStaging [
        autoconf
        hexdump
        perl
        python3
        gitMinimal
      ]
      ++ [
        bison
        flex
        fontforge
        makeBinaryWrapper
        pkg-config
      ]
      ++ lib.optional gettextSupport gettext
      ++ lib.optionals mingwSupport (
        if llvmSupport then
          [ llvm-mingw ]
        else
          mingwGccs ++ lib.optional stdenv.hostPlatform.isDarwin setupHookDarwin
      );

    buildInputs =
      lib.optionals useStaging (
        toBuildInputs pkgArches (
          pkgs:
          [
            pkgs.perl
            pkgs.autoconf
            pkgs.gitMinimal
          ]
          ++ lib.optional stdenv.hostPlatform.isLinux pkgs.util-linux
        )
      )
      ++ toBuildInputs pkgArches (
        pkgs:
        [
          pkgs.freetype
          pkgs.perl
          pkgs.libunwind
        ]
        ++ lib.optional stdenv.hostPlatform.isLinux pkgs.libcap
        ++ lib.optional stdenv.hostPlatform.isDarwin pkgs.libinotify-kqueue
        ++ lib.optional cupsSupport pkgs.cups
        ++ lib.optional dbusSupport pkgs.dbus
        ++ lib.optional cairoSupport pkgs.cairo
        ++ lib.optional odbcSupport pkgs.unixodbc
        ++ lib.optional netapiSupport pkgs.samba4
        ++ lib.optional cursesSupport pkgs.ncurses
        ++ lib.optional vaSupport pkgs.libva
        ++ lib.optional pcapSupport pkgs.libpcap
        ++ lib.optional v4lSupport pkgs.libv4l
        ++ lib.optional saneSupport pkgs.sane-backends
        ++ lib.optional gphoto2Support pkgs.libgphoto2
        ++ lib.optional krb5Support pkgs.libkrb5
        ++ lib.optional fontconfigSupport pkgs.fontconfig
        ++ lib.optional alsaSupport pkgs.alsa-lib
        ++ lib.optional pulseaudioSupport pkgs.libpulseaudio
        ++ lib.optional (xineramaSupport && x11Support) pkgs.libxinerama
        ++ lib.optional udevSupport pkgs.udev
        ++ lib.optional vulkanSupport (
          if stdenv.hostPlatform.isDarwin then moltenvk else pkgs.vulkan-loader
        )
        ++ lib.optional sdlSupport pkgs.SDL2
        ++ lib.optional usbSupport pkgs.libusb1
        ++ lib.optionals gstreamerSupport (
          with pkgs.gst_all_1;
          [
            gstreamer
            gst-plugins-base
            gst-plugins-good
            gst-plugins-ugly
            gst-libav
            gst-plugins-bad
          ]
        )
        ++ lib.optionals gtkSupport [
          pkgs.gtk3
          pkgs.glib
        ]
        ++ lib.optionals openclSupport [
          pkgs.opencl-headers
          pkgs.ocl-icd
        ]
        ++ lib.optionals tlsSupport [
          pkgs.openssl
          pkgs.gnutls
        ]
        ++ lib.optionals (openglSupport && !stdenv.hostPlatform.isDarwin) [
          pkgs.libGLU
          pkgs.libGL
          pkgs.libdrm
        ]
        ++ lib.optionals x11Support (
          with pkgs;
          [
            libx11
            libxcomposite
            libxcursor
            libxext
            libxfixes
            libxi
            libxrandr
            libxrender
            libxxf86vm
          ]
        )
        ++ lib.optionals waylandSupport (
          with pkgs;
          [
            wayland
            wayland-scanner
            libxkbcommon
            wayland-protocols
            wayland.dev
            libxkbcommon.dev
            libgbm
          ]
        )
        ++ lib.optionals ffmpegSupport [
          pkgs.ffmpeg-headless
        ]
        ++ lib.optionals smartcardSupport [
          pkgs.pcsclite
        ]
      );

    inherit patches;

    prePatch =
      if !useStaging then
        null
      else
        ''
          patchShebangs tools
          cp -r ${stagingPatches}/patches ${stagingPatches}/staging .
          chmod +w patches
          patchShebangs ./patches/gitapply.sh
          python3 ./staging/patchinstall.py DESTDIR="$PWD" --all ${
            lib.concatMapStringsSep " " (ps: "-W ${ps}") stagingPatches.disabledPatchsets
          }
        '';

    configureFlags =
      prevConfigFlags
      ++ lib.optional (stdenv.hostPlatform != stdenv.buildPlatform) "--with-wine-tools=${lib.getOutput "tools" pkgsBuildHost.wine64Packages.minimal}"
      ++ lib.optional stdenv.hostPlatform.isStatic "--without-freetype" # no idea why, but it was failing with "checking for -lfreetype... <...>-musl-1.2.6-bin/bin/ldd: conftest: Not a valid dynamic program"
      ++ lib.optionals waylandSupport [ "--with-wayland" ]
      ++ lib.optionals vulkanSupport [ "--with-vulkan" ]
      ++ lib.optionals ((stdenv.hostPlatform.isDarwin && !xineramaSupport) || !x11Support) [
        "--without-x"
      ]
      ++ lib.optionals smartcardSupport [ "--with-pcsclite" ];

    preConfigure =
      # Using `strip` from GNU binutils breaks ARM64EC binaries when they are stripped. Use `strip` from LLVM instead.
      lib.optionalString (stdenv.hostPlatform.isAarch64 && stdenv.cc.bintools.isGNU) ''
        export STRIP=${lib.getExe' buildPackages.llvmPackages.bintools "strip"};
        appendToVar configureFlags "STRIP=$STRIP"
      '';

    # Wine locates a lot of libraries dynamically through dlopen().  Add
    # them to the RPATH so that the user doesn't have to set them in
    # LD_LIBRARY_PATH.
    env.NIX_LDFLAGS = toString (
      map (path: "-rpath " + path) (
        map (x: "${lib.getLib x}/lib") ([ stdenv.cc.cc ] ++ finalAttrs.buildInputs)
        # libpulsecommon.so is linked but not found otherwise
        ++ lib.optionals pulseaudioSupport (
          map (x: "${lib.getLib x}/lib/pulseaudio") (toBuildInputs pkgArches (pkgs: [ pkgs.libpulseaudio ]))
        )
        ++ lib.optionals waylandSupport (
          map (x: "${lib.getLib x}/share/wayland-protocols") (
            toBuildInputs pkgArches (pkgs: [ pkgs.wayland-protocols ])
          )
        )
      )
    );
    # Just here to avoid rebuilds for now.
    env.NIX_CFLAGS_COMPILE = "";

    # Wine uses, e.g., `arm64ec-windows` instead of `arm64ec-w64-mingw32`, which causes tons of wrapper warnings.
    env.NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = llvmSupport;

    # Don't shrink the ELF RPATHs in order to keep the extra RPATH
    # elements specified above.
    dontPatchELF = true;

    ## FIXME
    # Add capability to ignore known failing tests
    # and enable doCheck
    doCheck = false;

    postInstall =
      let
        links = prefix: pkg: "ln -s ${pkg} $out/${prefix}/${pkg.name}";
      in
      ''
        mkdir -p "$tools"
        cp -avT tools "$tools/tools" # not a typo; grep `/configure` for `$wine_cv_toolsdir`
      ''
      + lib.optionalString embedInstallers ''
        mkdir -p $out/share/wine/gecko $out/share/wine/mono/
        ${lib.strings.concatStringsSep "\n" (
          (map (links "share/wine/gecko") geckos) ++ (map (links "share/wine/mono") monos)
        )}
      ''
      + lib.optionalString gstreamerSupport ''
        # Wrapping Wine is tricky.
        # https://github.com/NixOS/nixpkgs/issues/63170
        # https://github.com/NixOS/nixpkgs/issues/28486
        # The main problem is that wine-preloader opens and loads the wine(64) binary, and
        # breakage occurs if it finds a shell script instead of the real binary. We solve this
        # by setting WINELOADER to point to the original binary. Additionally, the locations
        # of the 32-bit and 64-bit binaries must differ only by the presence of "64" at the
        # end, due to the logic Wine uses to find the other binary (see get_alternate_loader
        # in dlls/kernel32/process.c). Therefore we do not use wrapProgram which would move
        # the binaries to ".wine-wrapped" and ".wine64-wrapped", but use makeBinaryWrapper
        # directly, and move the binaries to ".wine" and ".wine64". A binary wrapper keeps
        # bin/wine an ELF file, whose header winetricks reads to detect the WoW64 style:
        # https://github.com/NixOS/nixpkgs/issues/338367
        for i in wine wine64 ; do
          prog="$out/bin/$i"
          if [ -e "$prog" ]; then
            hidden="$(dirname "$prog")/.$(basename "$prog")"
            mv "$prog" "$hidden"
            makeBinaryWrapper "$hidden" "$prog" \
              ${lib.optionalString (lib.versionAtLeast version "10.1") "--inherit-argv0"} \
              --set WINELOADER "$hidden" \
              --prefix GST_PLUGIN_SYSTEM_PATH_1_0 ":" "$GST_PLUGIN_SYSTEM_PATH_1_0"
          fi
        done
      '';

    enableParallelBuilding = true;

    # https://bugs.winehq.org/show_bug.cgi?id=43530
    # https://github.com/NixOS/nixpkgs/issues/31989
    hardeningDisable = [
      "bindnow"
      "stackclashprotection"
    ]
    ++ lib.optional stdenv.hostPlatform.isDarwin "fortify"
    ++ lib.optional mingwSupport "format";

    passthru = {
      inherit pkgArches;
      tests = { inherit (nixosTests) wine; };
      updateScript = src.updateScript or null;
    };
    meta = {
      inherit version;
      homepage = "https://www.winehq.org/";
      license = lib.licenses.lgpl21Plus;
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryNativeCode # mono, gecko
      ];
      description =
        "Open Source implementation of the Windows API on top of X, OpenGL, and Unix"
        + lib.optionalString useStaging " (with staging patches)";
      inherit badPlatforms platforms;
      maintainers = with lib.maintainers; [
        avnik
        bendlas
        jmc-figueira
        kira-bruneau
        raskin
        reckenrode
      ];
      inherit mainProgram;
    };
  }
)
