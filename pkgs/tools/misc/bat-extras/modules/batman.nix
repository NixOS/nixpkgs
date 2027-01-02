{
  lib,
  stdenv,
  buildBatExtrasPkg,
  util-linux,
}:
buildBatExtrasPkg {
  name = "batman";
  dependencies = lib.optional stdenv.targetPlatform.isLinux util-linux;
  shellInit = {
    flags = [ "--export-env" ];
  };

  # Otherwise MANPAGER points to .batman-wrapped, which skips the wrapper's PATH
  postInstall = ''
    substituteInPlace $out/bin/.batman-wrapped \
      --replace-fail 'SELF_NC="''${BASH_SOURCE:-$0}"' "SELF_NC=\"$out/bin/batman\""
  '';

  meta.description = "Read system manual pages (man) using bat as the manual page formatter";
}
