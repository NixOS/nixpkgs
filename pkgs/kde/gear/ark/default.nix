{
  mkKdeDerivation,
  pkg-config,
  libarchive,
  libzip,
}:
mkKdeDerivation {
  pname = "ark";

  extraNativeBuildInputs = [ pkg-config ];

  extraBuildInputs = [
    libarchive
    (libzip.override { withOpenssl = true; })
  ];
  meta.mainProgram = "ark";
}
