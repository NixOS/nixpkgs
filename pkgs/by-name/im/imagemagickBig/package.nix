{
  imagemagick,
  lib,
}:
lib.lowPrio (
  imagemagick.override {
    ghostscriptSupport = true;
  }
)
