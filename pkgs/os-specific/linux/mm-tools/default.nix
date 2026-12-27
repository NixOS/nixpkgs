{
  lib,
  stdenv,
  linux,
  python3,
}:

let
  thpmapsPython = python3.withPackages (ps: [ ps.numpy ]);
in
stdenv.mkDerivation {
  pname = "mm-tools";
  inherit (linux) version src;

  makeFlags = [ "sbindir=${placeholder "out"}/bin" ];

  preConfigure = "cd tools/mm";

  postInstall = ''
    if [ -f "$out/bin/thpmaps" ]; then
      substituteInPlace "$out/bin/thpmaps" \
        --replace-fail '#!/usr/bin/env python3' '#!${thpmapsPython.interpreter}'
    fi
  '';

  meta = {
    inherit (linux.meta) license platforms;
    description = "Set of virtual memory tools";
    maintainers = [ lib.maintainers.jm5905938 ];
  };
}
