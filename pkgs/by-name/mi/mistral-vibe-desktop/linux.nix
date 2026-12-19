{
  pname,
  version,
  src,
  meta,

  lib,
  stdenv,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  dpkg,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libappindicator,
  libdrm,
  libgbm,
  libnotify,
  libpulseaudio,
  libsecret,
  libuuid,
  libxkbcommon,
  libxkbfile,
  makeWrapper,
  nspr,
  nss,
  pango,
  patchelf,
  pipewire,
  systemdLibs,
  wayland,
  xdg-utils,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
}:

let
  rpath =
    lib.makeLibraryPath [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      fontconfig
      freetype
      gdk-pixbuf
      glib
      gtk3
      libGL
      libappindicator
      libdrm
      libgbm
      libnotify
      libpulseaudio
      libsecret
      libuuid
      libxkbcommon
      libxkbfile
      nspr
      nss
      pango
      pipewire
      stdenv.cc.cc
      systemdLibs
      wayland
      libx11
      libxcb
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxrandr
      libxrender
      libxscrnsaver
      libxshmfence
      libxtst
    ]
    + ":${lib.getLib stdenv.cc.cc}/lib64";
in
stdenv.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;

  buildInputs = [ gtk3 ];

  nativeBuildInputs = [
    dpkg
    makeWrapper
    patchelf
  ];

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;
  dontBuild = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    # The deb ships a setuid chrome-sandbox, so `dpkg -x` refuses to unpack it.
    dpkg --fsys-tarfile $src | tar --extract

    mkdir -p $out/lib
    mv opt/Vibe $out/lib/mistral-vibe-desktop
    mv usr/share $out/share

    # Otherwise the Electron binary looks "suspicious" to the zygote
    chmod -R g-w $out

    for file in $(find $out -type f \( -perm /0111 -o -name "*.so*" \)); do
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" "$file" || true
      patchelf --set-rpath ${rpath}:$out/lib/mistral-vibe-desktop "$file" || true
    done

    makeWrapper $out/lib/mistral-vibe-desktop/le-chat-desktop $out/bin/mistral-vibe-desktop \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations,WebRTCPipeWireCapturer --enable-wayland-ime=true}}"

    # The bundled desktop entry points at the upstream install prefix
    mv $out/share/applications/ai.mistral.lechat.desktop.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail "Exec=/opt/Vibe/le-chat-desktop" "Exec=$out/bin/mistral-vibe-desktop" \
      --replace-fail "Icon=le-chat-desktop" "Icon=${pname}"

    mv $out/share/icons/hicolor/512x512/apps/le-chat-desktop.png $out/share/icons/hicolor/512x512/apps/${pname}.png

    runHook postInstall
  '';
}
