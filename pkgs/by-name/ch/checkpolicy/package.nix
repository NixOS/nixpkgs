{
  lib,
  stdenv,
  fetchurl,
  bison,
  flex,
  libsepol,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "checkpolicy";
  version = "3.12.1";
  inherit (libsepol) se_url;

  src = fetchurl {
    url = "${finalAttrs.se_url}/v${finalAttrs.version}/checkpolicy-${finalAttrs.version}.tar.gz";
    hash = "sha256-X1dn9DHn+XsMG11mFR4TIlTOjGKQbBO9woSyK5FaxV0=";
  };

  nativeBuildInputs = [
    bison
    flex
  ];
  buildInputs = [ libsepol ];

  makeFlags = [
    "PREFIX=$(out)"
    "LIBSEPOLA=${lib.getLib libsepol}/lib/libsepol.a"
  ];

  meta =
    removeAttrs libsepol.meta [
      "outputsToInstall"
      "name"
    ]
    // {
      description = "SELinux policy compiler";
      mainProgram = "checkpolicy";
    };
})
