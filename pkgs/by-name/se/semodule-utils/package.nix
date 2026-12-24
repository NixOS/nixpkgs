{
  lib,
  stdenv,
  fetchurl,
  libsepol,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "semodule-utils";
  version = "3.12.1";

  inherit (libsepol) se_url;

  src = fetchurl {
    url = "${finalAttrs.se_url}/v${finalAttrs.version}/semodule-utils-${finalAttrs.version}.tar.gz";
    hash = "sha256-1wTSHzMINHt6gx76bL8+UP5XO8Ib82/7qd9ihqUWqAM=";
  };

  buildInputs = [ libsepol ];

  makeFlags = [
    "PREFIX=$(out)"
    "LIBSEPOLA=${lib.getLib libsepol}/lib/libsepol.a"
  ];

  meta = {
    description = "SELinux policy core utilities (packaging additions)";
    license = lib.licenses.gpl2Only;
    inherit (libsepol.meta) homepage platforms maintainers;
  };
})
