{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  libsignal-ffi,
  zlib,
  versionCheckHook,
  nixosTests,
}:

let
  cppStdLib = if stdenv.hostPlatform.isDarwin then "-lc++" else "-lstdc++";
in
buildGoModule (finalAttrs: {
  pname = "mautrix-signal";
  version = "26.12";
  tag = "v0.2612.0";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "signal";
    inherit (finalAttrs) tag;
    hash = "sha256-aJYdf83/r3vX4Nmc5U6LfeZtggXzq0ohBhLOkQDTVnc=";
  };

  buildInputs = [
    stdenv.cc.cc.lib
    # must match the version used in https://github.com/mautrix/signal/tree/main/pkg/libsignalgo
    # see https://github.com/mautrix/signal/issues/401
    libsignal-ffi
    zlib
  ];

  env.CGO_LDFLAGS = toString [ cppStdLib ];

  vendorHash = "sha256-/mpB28RxsxtQqOB+5PlPV4/6QLLVdIGaTIows5RL2OM=";

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  doCheck = true;
  preCheck = ''
    # Needed by the tests to be able to find libstdc++
    export LD_LIBRARY_PATH="${stdenv.cc.cc.lib}/lib:$LD_LIBRARY_PATH"
  '';

  postCheck = ''
    unset LD_LIBRARY_PATH
  '';

  doInstallCheck = true;
  passthru.tests.mautrix-signal = nixosTests.mautrix-signal;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    homepage = "https://github.com/mautrix/signal";
    description = "Matrix-Signal puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      pentane
      ma27
      SchweGELBin
      logn
    ];
    mainProgram = "mautrix-signal";
  };
})
