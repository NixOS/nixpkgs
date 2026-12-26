{
  czkawka,
  ffmpeg,
}:

czkawka.wrapper.override {
  extraPackages = [ ffmpeg ];
}
