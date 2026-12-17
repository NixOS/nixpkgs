{
  lib,
  fetchFromGitHub,
  libev,
  buildDunePackage,
  cppo,
  dune-configurator,
  ppx_devtools-optcomp,
  ocplib-endian,
  ppxlib,
  version ? if lib.versionAtLeast ppxlib.version "0.36" then "6.1.4" else "5.9.1",
}:

buildDunePackage {
  pname = "lwt";
  inherit version;

  src = fetchFromGitHub {
    owner = "ocsigen";
    repo = "lwt";
    tag = version;
    hash =
      {
        "5.9.1" = "sha256-oPYLFugMTI3a+hmnwgUcoMgn5l88NP1Roq0agLhH/vI=";
        "5.9.2" = "sha256-pzowRN1wwaF2iMfMPE7RCtA2XjlaXC3xD0yznriVfu8=";
        "6.1.4" = "sha256-mI1K/krHZjVpYPb2n6opYONp04DaFMtj3Lx1DbrEvyk=";
      }
      ."${version}";
  };

  nativeBuildInputs = [ cppo ];
  buildInputs = [
    dune-configurator
  ]
  ++ lib.optionals (lib.versionAtLeast version "6.1.3") [
    ppx_devtools-optcomp
  ];
  propagatedBuildInputs = [
    libev
    ocplib-endian
  ];

  meta = {
    homepage = "https://ocsigen.org/lwt/";
    description = "Cooperative threads library for OCaml";
    maintainers = [ lib.maintainers.vbgl ];
    license = lib.licenses.mit;
  };
}
