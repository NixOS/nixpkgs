{
  lib,
  runCommand,
  dvdnavtex,
  dvdauthor,
  ffmpeg-headless,
}:

runCommand "dvdnavtex-extraction"
  {
    nativeBuildInputs = [
      dvdauthor
      ffmpeg-headless
    ];
    VIDEO_FORMAT = "NTSC";
    DVDNAVTEX_EXE = lib.getExe dvdnavtex;
  }
  ''
    for n in 1 2 3; do
      ffmpeg -nostdin -loglevel error \
        -f lavfi -i 'testsrc2=size=720x480:rate=30000/1001' \
        -f lavfi -i "sine=frequency=$((n * 100)):sample_rate=48000" \
        -t "$n" -target ntsc-dvd "title$n.mpg"
      dvdauthor -o fixture -t "title$n.mpg"
    done
    dvdauthor -o fixture -T

    export DVD_FIXTURE="$PWD/fixture"
    cd ${dvdnavtex.src}
    bash tests/integration.sh
    touch "$out"
  ''
