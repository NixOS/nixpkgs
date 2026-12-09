{
  lib,
  stdenv,
  fetchzip,
  pkg-config,
  lv2,
  fftwFloat,
  fontconfig,
  cairo,
  libx11,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zita-lv2";
  # Upstream only ships an unversioned tarball; see passthru note below.
  version = "0-unstable-2026-11-27";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://web.archive.org/web/20261208210713/https://kokkinizita.linuxaudio.org/linuxaudio/downloads/zita-lv2-source.tar.xz";
    hash = "sha256-xISuF3i0K3LaOZHAIuE+YIJVt0CqHiBbfNKRJDQOkPY=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    lv2
    fftwFloat
    fontconfig
    cairo
    libx11
  ];

  makeFlags = [
    "PKGCONF=${stdenv.cc.targetPrefix}pkg-config"
  ];

  # Layout: the plugins (zita-*-lv2) statically link libzita-lv2x11, which
  # must be built and installed into the local inc/ and lib/ first. The
  # plugin Makefiles install into $(HOME)/.lv2, so we override HOME and move
  # the result to $out/lib/lv2 afterwards.
  buildPhase = ''
    runHook preBuild

    mkdir -p inc lib
    make -C zita-lv2x11/source "''${makeFlags[@]}" -j"$NIX_BUILD_CORES"
    make -C zita-lv2x11/source install

    for plugin in zita-*-lv2; do
      make -C "$plugin" "''${makeFlags[@]}" -j"$NIX_BUILD_CORES"
    done

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib
    for plugin in zita-*-lv2; do
      make -C "$plugin" install HOME="$out/lib"
    done
    mv $out/lib/.lv2 $out/lib/lv2

    runHook postInstall
  '';

  meta = {
    description = "Zita LV2 plugins: auto-tuner, equaliser and look-ahead peak limiter";
    homepage = "https://kokkinizita.linuxaudio.org/linuxaudio/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ magnetophon ];
    platforms = [ "x86_64-linux" ];
  };
})
