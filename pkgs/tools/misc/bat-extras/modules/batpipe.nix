{
  lib,
  stdenv,
  bash,
  buildBatExtrasPkg,
  less,
  procps,
}:
buildBatExtrasPkg {
  name = "batpipe";
  dependencies = [
    less
    procps
  ];
  shellInit = {
    flags = [ ];
  };

  patches = lib.optionals stdenv.hostPlatform.isDarwin [
    ../patches/batpipe-skip-detection-tests.patch
  ];

  postPatch = ''
    substituteInPlace test/suite/batpipe.sh \
      --replace-fail "#!/usr/bin/env bash" "#!${lib.getExe bash}"
  '';

  # Otherwise LESSOPEN points to .batpipe-wrapped, which skips the wrapper's PATH
  postInstall = ''
    substituteInPlace $out/bin/.batpipe-wrapped \
      --replace-fail 'SELF_NC="''${BASH_SOURCE:-$0}"' "SELF_NC=\"$out/bin/batpipe\""
  '';

  meta.description = "Less (and soon bat) preprocessor for viewing more types of files in the terminal";
}
