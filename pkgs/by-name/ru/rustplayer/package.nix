{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  alsa-lib,
  ffmpeg_6,
}:

rustPlatform.buildRustPackage {
  pname = "rustplayer";
  version = "1.1.2-unstable-2026-06-02";

  src = fetchFromGitHub {
    fetchSubmodules = true;
    owner = "Kingtous";
    repo = "RustPlayer";
    rev = "c7012fb0671cc2755d739a52942f66e3ac3bb438";
    hash = "sha256-Ul1e/aLsEsTBPM3SVUcWcPwy62W4mnjXpllVOXIVEwA=";
  };

  postPatch = ''
    substituteInPlace thirdparty/ffmpeg-decoder-rs/Cargo.toml \
      --replace-fail ', "static", "build"]' ']'
  ''; 
  cargoHash = "sha256-Z/bIPcsy97PvabSckNHfJcY96ZlLxi72OMTtFctF/eE=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];
  buildInputs = [
    alsa-lib
    openssl
    ffmpeg_6
  ];

  checkFlags = [
    # network required
    "--skip=fetch_and_play"
  ];

  meta = {
    homepage = "https://github.com/Kingtous/RustPlayer";
    description = "Local audio player and network m3u8 radio player using a terminal interface";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ oluceps ];
    platforms = lib.platforms.unix;
  };
}
