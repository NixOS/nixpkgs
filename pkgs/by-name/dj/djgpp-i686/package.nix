{
  lib,
  djgpp-i586,
}:

lib.lowPrio (
  (djgpp-i586.override {
    targetArchitecture = "i686";
  }).overrideAttrs
    {
      pname = "djgpp-i686";
    }
)
