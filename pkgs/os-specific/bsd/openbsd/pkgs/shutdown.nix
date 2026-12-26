{
  lib,
  mkDerivation,
  reboot,
  wall,
}:
mkDerivation {
  path = "sbin/shutdown";

  makeFlags = [ "BINMODE=0550" ];

  postPatch = ''
    substituteInPlace $BSDSRCDIR/sbin/shutdown/pathnames.h \
      --replace-fail /sbin/halt ${reboot}/bin/halt \
      --replace-fail /sbin/reboot ${reboot}/bin/reboot \
      --replace-fail /usr/bin/wall ${wall}/bin/wall
  '';

  meta = {
    description = "Schedule a system halt or reboot";
    license = lib.licenses.bsd3;
    mainProgram = "shutdown";
  };
}
