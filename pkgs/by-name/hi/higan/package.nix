{
  lib,
  SDL2,
  alsa-lib,
  coreutils,
  fetchFromGitHub,
  gtk3,
  gtksourceview3,
  libGL,
  libGLU,
  libx11,
  libxv,
  libao,
  libicns,
  libpulseaudio,
  makeWrapper,
  openal,
  installShellFiles,
  pkg-config,
  runtimeShell,
  stdenv,
  udev,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "higan";
  version = "115-unstable-2025-09-02";

  src = fetchFromGitHub {
    owner = "higan-emu";
    repo = "higan";
    rev = "8f4df010715298455b92cfc0821ea833770a8b5a";
    hash = "sha256-sYMVe+Sj8tR7Off+Cgl+4pndTIforXgIOMoXrAdyd9s=";
  };

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
    makeWrapper
  ];

  buildInputs = [
    SDL2
    libao
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    gtk3
    gtksourceview3
    libGL
    libGLU
    libx11
    libxv
    libpulseaudio
    openal
    udev
  ];

  patches = [
    # Includes cmath header
    ./patches/0001-include-cmath.patch
    # Uses png2icns instead of sips
    ./patches/0002-sips-to-png2icns.patch
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # hiro's Cocoa label and viewport fill their dirty rect, which can be the
    # whole window and paints over the video; fill only their own bounds, as in
    # https://github.com/ares-emulator/ares/commit/693447d0e038188035d81e3d0d54c404e494efb1
    ./patches/0003-hiro-cocoa-draw-in-bounds.patch
  ];

  # higan runs icarus from PATH to import and identify games, which fails
  # when it's started from a desktop launcher or the macOS Dock
  postPatch = ''
    substituteInPlace higan-ui/panel-items/port-connector.cpp higan-ui/emulator/platform.cpp \
      --replace-fail 'execute("icarus"' 'execute("${placeholder "out"}/bin/icarus"'
  '';

  # nall/traits.hpp specializes std::is_signed for int128_t, which clang rejects by default
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";

  dontConfigure = true;

  enableParallelBuilding = true;

  buildPhase =
    let
      platform =
        if stdenv.hostPlatform.isLinux then
          "linux"
        else if stdenv.hostPlatform.isDarwin then
          "macos"
        else if stdenv.hostPlatform.isBSD then
          "bsd"
        else if stdenv.hostPlatform.isWindows then
          "windows"
        else
          throw "Unknown platform for higan: ${stdenv.hostPlatform.system}";
      hiro = if stdenv.hostPlatform.isDarwin then "cocoa" else "gtk3";
    in
    ''
      runHook preBuild

      make -C higan-ui -j$NIX_BUILD_CORES \
        compiler=${stdenv.cc.targetPrefix}c++ \
        platform=${platform} \
        openmp=true \
        hiro=${hiro} \
        build=accuracy \
        local=false \
        cores="cv fc gb gba md ms msx ngp pce sfc sg ws"

      make -C icarus -j$NIX_BUILD_CORES \
        compiler=${stdenv.cc.targetPrefix}c++ \
        platform=${platform} \
        openmp=true \
        hiro=${hiro}

      runHook postBuild
    '';

  installPhase = ''
    runHook preInstall

  ''
  + (
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/Applications $out/bin
        mv higan-ui/out/higan.app icarus/out/icarus.app $out/Applications/
        makeWrapper $out/Applications/higan.app/Contents/MacOS/higan $out/bin/higan
        makeWrapper $out/Applications/icarus.app/Contents/MacOS/icarus $out/bin/icarus
      ''
    else
      ''
        installBin higan-ui/out/higan icarus/out/icarus

        install -d $out/share/applications
        install higan-ui/resource/higan.desktop -t $out/share/applications/
        install icarus/resource/icarus.desktop -t $out/share/applications/

        install -d $out/share/pixmaps
        install higan/higan/resource/higan.svg $out/share/pixmaps/higan-icon.svg
        install higan/higan/resource/logo.png $out/share/pixmaps/higan-icon.png
        install icarus/resource/icarus.svg $out/share/pixmaps/icarus-icon.svg
        install icarus/resource/icarus.png $out/share/pixmaps/icarus-icon.png
      ''
  )
  + ''
    install -d $out/share/higan
    cp -rd extras/ higan/System/ $out/share/higan/

    install -d $out/share/icarus
    cp -rd icarus/Database icarus/Firmware $out/share/icarus/
  ''
  + (
    # A dirty workaround, suggested by @cpages:
    # we create a first-run script to populate
    # $HOME with all the stuff needed at runtime
    let
      dest =
        if stdenv.hostPlatform.isDarwin then
          "\\$HOME/Library/Application Support/higan"
        else
          "\\$HOME/higan";
    in
    ''
      mkdir -p $out/bin
      cat <<EOF > $out/bin/higan-init.sh
      #!${runtimeShell}

      ${lib.getExe' coreutils "cp"} --recursive --update $out/share/higan/System/ "${dest}"/

      EOF

      chmod +x $out/bin/higan-init.sh
    ''
  )
  + ''

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater {
    # skip the rolling "nightly" tag
    tagFormat = "v*";
    tagPrefix = "v";
  };

  meta = {
    homepage = "https://github.com/higan-emu/higan";
    description = "Open-source, cycle-accurate multi-system emulator";
    longDescription = ''
      higan is a multi-system emulator, originally developed by Near, with an
      uncompromising focus on accuracy and code readability.

      It currently emulates the following systems: Famicom, Famicom Disk System,
      Super Famicom, Super Game Boy, Game Boy, Game Boy Color, Game Boy Advance,
      Game Boy Player, SG-1000, SC-3000, Master System, Game Gear, Mega Drive,
      Mega CD, PC Engine, SuperGrafx, MSX, MSX2, ColecoVision, Neo Geo Pocket,
      Neo Geo Pocket Color, WonderSwan, WonderSwan Color, SwanCrystal, Pocket
      Challenge V2.
    '';
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
})
# TODO: select between Qt and GTK3
# TODO: call Darwin hackers to deal with respective problems
