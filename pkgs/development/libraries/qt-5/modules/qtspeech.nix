{
  lib,
  qtModule,
  qtbase,
  stdenv,
  speechd-minimal,
  pkg-config,
}:

qtModule {
  pname = "qtspeech";
  propagatedBuildInputs = [ qtbase ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ speechd-minimal ];
  nativeBuildInputs = [ pkg-config ];
  outputs = [
    "out"
    "dev"
  ];
}
