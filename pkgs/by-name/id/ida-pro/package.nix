{
  pkgs,
  lib,
  extraFiles ? "",
  hexPatches ? [ ],
  # hexPatches: hex patterns to substitute in specified files immediately after
  # install. Can be used, for example, to replace the embedded SSL certificates
  # for compatibility with a self-hosted Lumina server.
  # Since IDA Pro is distributed as a binary, such patching is the only recourse
  # available to us for interoperability purposes.
  ...
}:
let
  pythonForIDA = pkgs.python313.withPackages (ps: with ps; [ rpyc ]);

  # stdenv's patchelf corrupts the bundled Shiboken library, and 0.19.2 leaves
  # git-ida crashing after its interpreter and RPATH are rewritten.
  # Drop this override once patchelfUnstable includes the 0.19.3 fixes.
  patchelf = pkgs.patchelfUnstable.overrideAttrs (
    finalAttrs: _: {
      version = "0.19.3";
      src = pkgs.fetchFromGitHub {
        owner = "NixOS";
        repo = "patchelf";
        tag = finalAttrs.version;
        hash = "sha256-jeHuH5wi8yEs148ApY636xkVhp4jT5tRZHTluW4AQtY=";
      };
    }
  );

  patchScript = lib.concatMapStringsSep "\n" (
    p:
    let
      forcecntDecl = lib.optionalString (p ? assertCount) "my $forcecnt = ${toString p.assertCount};";
    in
    ''
      perl -0777 -pi -e '${forcecntDecl} my $cnt = (s/\Q''${\pack("H*","${p.from}")}\E/''${\pack("H*","${p.to}")}/g) || 0; die "Expected $forcecnt substitutions, did $cnt\n" if defined $forcecnt && $cnt != $forcecnt' "$IDADIR/${p.filename}"
    ''
  ) hexPatches;
in
pkgs.stdenv.mkDerivation rec {
  pname = "ida-pro";
  version = "9.5.261026";
  strictDeps = true;
  __structuredAttrs = true;

  src = pkgs.requireFile {
    name = "ida-pro_95_x64linux.run";
    url = "https://my.hex-rays.com/";
    hash = "sha256-+LvHkEq3qxuGS7qmmDdDltUq+s08OUA9tt/y0M81UHU=";
  };

  desktopItem = pkgs.makeDesktopItem {
    name = "ida-pro";
    exec = "ida";
    comment = meta.description;
    desktopName = "IDA Pro";
    genericName = "Interactive Disassembler";
    categories = [ "Development" ];
    startupWMClass = "IDA";
  };
  desktopItems = [ desktopItem ];

  nativeBuildInputs = with pkgs; [
    patchelf
    makeWrapper
    copyDesktopItems
    autoPatchelfHook
    perl
  ];

  # We just get a runfile in $src, so no need to unpack it.
  dontUnpack = true;

  # Add everything to the RPATH, in case IDA decides to dlopen things.
  runtimeDependencies = with pkgs; [
    cairo
    dbus
    fontconfig
    freetype
    glib
    gtk3
    libdrm
    libGL
    libkrb5
    libsecret
    libunwind
    libxkbcommon
    libsecret
    openssl.out
    stdenv.cc.cc
    libice
    libsm
    libx11
    libxau
    libxcb
    libxext
    libxi
    libxrender
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-wm
    zlib
    curl.out
    pythonForIDA
  ];
  autoPatchelfIgnoreMissingDeps = [
    "libQt6WaylandCompositor.so.6"
    "libQt6WlShellIntegration.so.6"
  ];
  buildInputs =
    runtimeDependencies
    ++ (with pkgs; qt6.qtbase.propagatedBuildInputs ++ qt6.qtwayland.propagatedBuildInputs);

  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    function print_debug_info() {
      if [ -f installbuilder_installer.log ]; then
        cat installbuilder_installer.log
      else
        echo "No debug information available."
      fi
    }

    trap print_debug_info EXIT

    mkdir -p $out/bin $out/lib $out/opt/.local/share/applications

    # IDA depends on quite some things extracted by the runfile, so first extract everything
    # into $out/opt, then remove the unnecessary files and directories.
    IDADIR="$out/opt"
    # IDA doesn't always honor `--prefix`, so we need to hack and set $HOME here.
    HOME="$out/opt"

    # Invoke the installer with the dynamic loader directly, avoiding the need
    # to copy it to fix permissions and patch the executable.
    $(cat $NIX_CC/nix-support/dynamic-linker) $src \
      --mode unattended --debuglevel 4 --prefix $IDADIR

    ${patchScript}

    # Link the exported libraries to the output.
    for lib in $IDADIR/*.so $IDADIR/*.so.6; do
      ln -s $lib $out/lib/$(basename $lib)
    done

    # Manually patch libraries that dlopen stuff.
    patchelf --add-needed libpython3.13.so $out/lib/libida.so
    patchelf --add-needed libcrypto.so $out/lib/libida.so
    patchelf --add-needed libsecret-1.so.0 $out/lib/libida.so

    # Some libraries come with the installer.
    addAutoPatchelfSearchPath $IDADIR

    # Link the binaries to the output.
    # Also, hack the PATH so that pythonForIDA is used over the system python.
    for bb in ida; do
      wrapProgram $IDADIR/$bb \
        --set IDADIR $IDADIR \
        --prefix QT_PLUGIN_PATH : $IDADIR/plugins/platforms \
        --prefix PYTHONPATH : $out/bin/idalib/python \
        --prefix PATH : ${pythonForIDA}/bin:$IDADIR \
        --prefix LD_LIBRARY_PATH : $out/lib
      ln -s $IDADIR/$bb $out/bin/$bb
    done

    if [ -n "${extraFiles}" ]
      then cp -r "${extraFiles}"/* $out/opt/
    fi

    runHook postInstall
  '';

  meta = with lib; {
    description = "The world's smartest and most feature-full disassembler";
    homepage = "https://hex-rays.com/ida-pro/";
    license = licenses.unfree;
    mainProgram = "ida";
    maintainers = with maintainers; [
      msanft
      yanmaani
    ];
    platforms = [ "x86_64-linux" ]; # Right now, the installation script only supports Linux.
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
