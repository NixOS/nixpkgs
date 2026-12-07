{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  xorg-server,
  util-macros,
  tab-window-manager,
  libxtst,
  libxrandr,
  libxi,
  libxft,
  libxfont_2,
  libxext,
  libxdamage,
  libx11,
  libsm,
  libice,
  font-util,
  xsetroot,
  xorgproto,
  xkbcomp,
  xauth,
  libxkbfile,
  libpciaccess,
  xkeyboard_config,
  zlib,
  libjpeg_turbo,
  pixman,
  fltk,
  cmake,
  gettext,
  libtool,
  libGLU,
  gnutls,
  gawk,
  pam,
  nettle_4,
  xterm,
  openssh,
  perl,
  makeWrapper,
  nixosTests,
  ffmpeg,
  autoconf,
  automake,
  libuuid,
  libxkbcommon,
  pipewire,
  wayland,
  wayland-scanner,
  waylandSupport ? stdenv.hostPlatform.isLinux,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.16.2";
  pname = "tigervnc";

  src = fetchFromGitHub {
    owner = "TigerVNC";
    repo = "tigervnc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yyJCtv48gKftyYND0v18qvh4gimxJt22vxiZBSNZ07U=";
  };

  patches = [
    (fetchpatch {
      # https://github.com/TigerVNC/tigervnc/pull/2093
      # nettle_4 compatibility
      # github patch does not cleanly apply, but we can use the rebased version from fedora instead
      url = "https://src.fedoraproject.org/rpms/tigervnc/raw/10d2f56c809d1392cd0ea92c3e9118c89b2b2dab/f/tigervnc-nettle4.patch";
      hash = "sha256-D0vJkV+2sisx6m5/uaQ3+V+co+Yxre1baQrDnjPzzrI=";
    })
  ];

  postPatch =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      sed -i -e '/^\$cmd \.= " -pn";/a$cmd .= " -xkbdir ${xkeyboard_config}/etc/X11/xkb";' unix/vncserver/vncserver.in
      fontPath=
      substituteInPlace vncviewer/vncviewer.cxx \
         --replace-fail '"/usr/bin/ssh' '"${openssh}/bin/ssh'
      source_top="$(pwd)"
    ''
    # On Mac, do not build a .dmg, instead move the built .app to the source dir.
    # Also drop the script's trailing `exit`: it fires an EXIT trap that
    # `rm -rf`s the temp dir, which would delete the .app before the move we
    # append below can run (the move would otherwise be unreachable dead code
    # after `exit`).
    + ''
      gawk -i inplace 'BEGIN { del=0 } /hdiutil/ { del=2 } /^exit$/ { next } del<=0 { print } /$VERSION.dmg/ { del -= 1 }' release/makemacapp.in
      echo "mv \"\$APPROOT\" \"\$SRCDIR/\"" >> release/makemacapp.in
    '';

  dontUseCmakeBuildDir = true;

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_INSTALL_PREFIX" (placeholder "out"))
    (lib.cmakeFeature "CMAKE_INSTALL_SBINDIR" "${placeholder "out"}/bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBEXECDIR" "${placeholder "out"}/bin")
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    (lib.cmakeBool "ENABLE_WAYLAND" waylandSupport)
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    "-Wno-error=array-bounds"
  ];

  postBuild =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      export NIX_CFLAGS_COMPILE="$NIX_CFLAGS_COMPILE -Wno-error=int-to-pointer-cast -Wno-error=pointer-to-int-cast"
      export CXXFLAGS="$CXXFLAGS -fpermissive"
      # Build Xvnc
      tar xf ${xorg-server.src}
      cp -R xorg*/* unix/xserver
      pushd unix/xserver
      version=$(echo ${xorg-server.name} | sed 's/.*-\([0-9]\+\).[0-9]\+.*/\1/g')
      patch -p1 < "$source_top/unix/xserver$version.patch"
      autoreconf -vfi
      ./configure $configureFlags  --disable-devel-docs --disable-docs \
          --disable-xorg --disable-xnest --disable-xvfb --disable-dmx \
          --disable-xwin --disable-xephyr --disable-kdrive --with-pic \
          --disable-xorgcfg --disable-xprint --disable-static \
          --enable-composite --disable-xtrap --enable-xcsecurity \
          --disable-{a,c,m}fb \
          --disable-xwayland \
          --disable-config-dbus --disable-config-udev --disable-config-hal \
          --disable-xevie \
          --disable-dri --disable-dri2 --disable-dri3 --enable-glx \
          --enable-install-libxf86config \
          --prefix="$out" --disable-unit-tests \
          --with-xkb-path=${xkeyboard_config}/share/X11/xkb \
          --with-xkb-bin-directory=${xkbcomp}/bin \
          --with-xkb-output=$out/share/X11/xkb/compiled
      make TIGERVNC_SRC=$src TIGERVNC_BUILDDIR=`pwd`/../.. -j$NIX_BUILD_CORES
      popd
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      make dmg
    '';

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      pushd unix/xserver/hw/vnc
      make TIGERVNC_SRC=$src TIGERVNC_BUILDDIR=`pwd`/../../../.. install
      popd
      rm -f $out/lib/xorg/protocol.txt

      wrapProgram $out/bin/vncserver \
        --prefix PATH : ${
          lib.makeBinPath [
            xterm
            tab-window-manager
            xsetroot
            xauth
          ]
        }
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p $out/Applications
      mv 'TigerVNC.app' $out/Applications/
      rm $out/bin/vncviewer
      echo "#!/usr/bin/env bash
      open $out/Applications/TigerVNC.app --args \$@" >> $out/bin/vncviewer
      chmod +x $out/bin/vncviewer
    '';

  buildInputs = [
    fltk
    gnutls
    libjpeg_turbo
    pixman
    gawk
    ffmpeg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux (
    [
      nettle_4
      pam
      perl
      xorgproto
      util-macros
      libxtst
      libxext
      libx11
      libxext
      libice
      libxi
      libsm
      libxft
      libxkbfile
      libxfont_2
      libpciaccess
      libGLU
      libxrandr
      libxdamage
    ]
    ++ xorg-server.buildInputs
    ++ lib.optionals waylandSupport [
      libuuid
      libxkbcommon
      pipewire
      wayland
    ]
  );

  nativeBuildInputs = [
    cmake
    gettext
    autoconf
    automake
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux (
    [
      font-util
      libtool
      makeWrapper
      util-macros
      zlib
    ]
    ++ xorg-server.nativeBuildInputs
    ++ lib.optionals waylandSupport [
      wayland-scanner
    ]
  );

  propagatedBuildInputs = lib.optionals stdenv.hostPlatform.isLinux xorg-server.propagatedBuildInputs;

  passthru.tests.tigervnc = nixosTests.tigervnc;

  meta = {
    homepage = "https://tigervnc.org/";
    license = lib.licenses.gpl2Plus;
    description = "Fork of tightVNC, made in cooperation with VirtualGL";
    maintainers = [ ];
    platforms = lib.platforms.unix;
    # Prevent a store collision.
    priority = 4;
    mainProgram = "vncviewer";
  };
})
