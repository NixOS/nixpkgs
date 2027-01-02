{
  lib,
  stdenv,
  mkMautrixBridge,
  libsignal-ffi,
  zlib,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

let
  cppStdLib = if stdenv.hostPlatform.isDarwin then "-lc++" else "-lstdc++";
in
mkMautrixBridge (finalAttrs: {
  pname = "mautrix-signal";
  version = "26.12";
  tag = "v0.2612.0";
  hash = "sha256-aJYdf83/r3vX4Nmc5U6LfeZtggXzq0ohBhLOkQDTVnc=";
  vendorHash = "sha256-/mpB28RxsxtQqOB+5PlPV4/6QLLVdIGaTIows5RL2OM=";

  inherit withGoolm;

  buildInputs = (lib.optional withGoolm stdenv.cc.cc.lib) ++ [
    # must match the version used in https://github.com/mautrix/signal/tree/main/pkg/libsignalgo
    # see https://github.com/mautrix/signal/issues/401
    libsignal-ffi
    zlib
  ];

  env = lib.optionalAttrs withGoolm {
    CGO_LDFLAGS = toString [ cppStdLib ];
  };

  doCheck = true;

  preCheck = ''
    # Needed by the tests to be able to find libstdc++
    export LD_LIBRARY_PATH="${stdenv.cc.cc.lib}/lib:$LD_LIBRARY_PATH"
  '';

  postCheck = ''
    unset LD_LIBRARY_PATH
  '';

  meta = {
    description = "Matrix-Signal puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      pentane
      ma27
      SchweGELBin
      logn
    ];
  };
})
