{
  lib,
  SDL2,
  alsa-lib,
  fetchFromGitHub,
  gtk3,
  gtksourceview3,
  libx11,
  libxv,
  libao,
  libicns,
  libpulseaudio,
  makeWrapper,
  openal,
  pkg-config,
  stdenv,
  udev,
  unstableGitUpdater,
  wrapGAppsHook3,
  writeShellScript,
}:

stdenv.mkDerivation {
  pname = "bsnes-hd";
  version = "10.6-unstable-2024-10-21";

  src = fetchFromGitHub {
    owner = "DerKoun";
    repo = "bsnes-hd";
    rev = "0bb7b8645e22ea2476cabd58f32e987b14686601";
    hash = "sha256-YzWSZMn6v5hWIHnp6KmmpevCsf35Vi2BCcmFMnrFPH0=";
  };

  patches = [
    # Replace invocation of `sips` with an equivalent invocation of `png2icns`
    # while assembling the .app directory hierarchy in the macos build. The
    # `sips` executable isn't in our environment during the build, but
    # `png2icns` is available by way of the dependency on libicns.
    ./patches/0000-macos-replace-sips-with-png2icns.patch

    # During `make install` on macos the Makefile wants to move the .app into
    # the current user's home directory. This patches the Makefile such that the
    # .app ends up in $(prefix)/Applications. The $(prefix) variable will be set
    # to $out, so this will result in the .app ending up in the Applications
    # directory in the current nix profile.
    ./patches/0001-macos-copy-app-to-prefix.patch

    # hiro's Cocoa label and viewport fill their dirty rect, which on macOS 14+
    # can be the whole window, painting over the video. Fill only their own
    # bounds, as in
    # https://github.com/ares-emulator/ares/commit/693447d0e038188035d81e3d0d54c404e494efb1
    ./patches/0002-macos-hiro-draw-in-bounds.patch
  ];

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
    makeWrapper
  ];

  buildInputs = [
    SDL2
    libao
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
    libxv
    udev
    gtk3
    gtksourceview3
    alsa-lib
    openal
    libpulseaudio
  ];

  makeFlags = [
    "-C bsnes"
    "prefix=$(out)"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ "hiro=gtk3" ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ "hiro=cocoa" ];

  enableParallelBuilding = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/bin
    makeWrapper $out/{Applications/bsnes.app/Contents/MacOS,bin}/bsnes
  '';

  # https://github.com/bsnes-emu/bsnes/issues/107
  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(
      --prefix GDK_BACKEND : x11
    )
  '';

  passthru = {
    updateScript = unstableGitUpdater {
      tagConverter = writeShellScript "bsnes-hd-tag-converter.sh" ''
        sed -e 's/^beta_//g' -e 's/_/./g'
      '';
    };
  };

  meta = {
    homepage = "https://github.com/DerKoun/bsnes-hd";
    description = "Fork of bsnes that adds HD video features";
    license = lib.licenses.gpl3Only;
    mainProgram = "bsnes";
    maintainers = with lib.maintainers; [
      stevebob
    ];
    platforms = lib.platforms.unix;
  };
}
