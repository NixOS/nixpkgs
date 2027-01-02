{
  lib,
  stdenv,
  fetchFromGitHub,
  _experimental-update-script-combinators,
  alsa-lib,
  asciidoctor,
  cmake,
  easyrpg-rtp,
  fluidsynth,
  fmt,
  freetype,
  harfbuzz,
  lhasa,
  liblcf,
  libpng,
  libsndfile,
  libvorbis,
  libxmp,
  mpg123,
  nix-update-script,
  nlohmann_json,
  opusfile,
  pixman,
  pkg-config,
  sdl3,
  soundfont-fluid,
  speexdsp,
  versionCheckHook,
  wildmidi,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "easyrpg-player";
  version = "0.8.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "EasyRPG";
    repo = "Player";
    tag = finalAttrs.version;
    hash = "sha256-9bjL+agKXn6zYkJY6keXQJcxF6hzgSfGvYy9T+hBo0E=";
    # shared with libretro.easyrpg
    fetchSubmodules = true;
  };

  postPatch = ''
    substituteInPlace src/decoder_fluidsynth.cpp \
      --replace-fail "/usr/share/soundfonts" "${soundfont-fluid}/share/soundfonts" \
      --replace-fail "FluidR3_GM.sf2" "FluidR3_GM2-2.sf2"
    substituteInPlace src/decoder_wildmidi.cpp \
      --replace-fail "/etc/wildmidi/wildmidi.cfg" "${wildmidi}/etc/wildmidi/wildmidi.cfg"
    substituteInPlace src/filefinder_rtp.cpp \
      --replace-fail "// Add all found paths from the environment" \
        'env_paths.push_back("${easyrpg-rtp}/share/rtp/" + version_str);'
  '';

  nativeBuildInputs = [
    asciidoctor
    cmake
    pkg-config
  ];

  buildInputs = [
    fluidsynth
    fmt
    freetype
    harfbuzz
    lhasa
    liblcf
    libpng
    libsndfile
    libvorbis
    libxmp
    mpg123
    nlohmann_json
    opusfile
    pixman
    sdl3
    speexdsp
    wildmidi
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ alsa-lib ];

  cmakeFlags = [
    (lib.cmakeBool "PLAYER_ENABLE_TESTS" finalAttrs.doCheck)
    # Defaults to the build date, which is always 1980-01-01 in the sandbox
    (lib.cmakeFeature "PLAYER_VERSION_APPEND" "")
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir $out/bin
    mv Package $out/Applications
    ln -s "$out/Applications/EasyRPG Player.app/Contents/MacOS/EasyRPG Player" $out/bin/easyrpg-player
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (nix-update-script { attrPath = "liblcf"; })
    (nix-update-script { })
  ];

  meta = {
    description = "RPG Maker 2000/2003 and EasyRPG games interpreter";
    longDescription = ''
      EasyRPG Player runs games made with RPG Maker 2000 and 2003.

      Many of these games need the RPG Maker Runtime Package (RTP). The free
      replacement from `easyrpg-rtp` is used by default, but it does not cover
      every file. The original RTP is unfree and has to be obtained separately.
      To use it, place the folders that contain `CharSet`, `ChipSet`, etc. at:

      - `~/.local/share/rtp/2000`
      - `~/.local/share/rtp/2003`

      Alternatively, set `RPG2K_RTP_PATH` and `RPG2K3_RTP_PATH` to their
      locations, or pass `--rtp-path <path>`.

      Files from the original RTP take precedence, and `easyrpg-rtp` fills in
      any that are missing. Use `--no-rtp` to disable both.
    '';
    homepage = "https://easyrpg.org/";
    changelog = "https://github.com/EasyRPG/Player/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.all;
    mainProgram = "easyrpg-player";
  };
})
