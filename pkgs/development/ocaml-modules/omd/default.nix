{
  lib,
  buildDunePackage,
  fetchurl,
  uunf,
  uutf,
  uucp,
  dune-build-info,
  ppx_expect,
  version ? "1.3.2",
}:

buildDunePackage (finalAttrs: {
  pname = "omd";
  version = version;

  minimalOCamlVersion =
    {
      "2.0.0.alpha4" = "4.13";
      "1.3.2" = "4.03";

    }
    ."${version}";

  src = fetchurl {
    url = "https://github.com/ocaml/omd/releases/download/${version}/omd-${version}.tbz";
    sha256 =
      {
        "2.0.0.alpha4" = "sha256-k5aWl4dbAFuCJebTR10SluxF6YaAu9IZRcmkv2pi3xw=";
        "1.3.2" = "sha256-YCPhZCYx8I9njrVyWCCHnte7Wj/+53fN7evCjB+F+ts=";
      }
      ."${version}";
  };

  preBuild = lib.optionalString (!lib.versionAtLeast finalAttrs.version "2.0.0.alpha4") ''
    substituteInPlace src/dune --replace "bytes)" ")"
  '';

  buildInputs = lib.optionals (lib.versionAtLeast finalAttrs.version "2.0.0.alpha4") [
    dune-build-info
    uunf
    uucp
    uutf
  ];
  doCheck = lib.versionAtLeast finalAttrs.version "2.0.0.alpha4";
  checkInputs = lib.optionals (lib.versionAtLeast finalAttrs.version "2.0.0.alpha4") [ ppx_expect ];

  meta = {
    description = "Extensible Markdown library and tool in OCaml";
    homepage = "https://github.com/ocaml/omd";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vbgl ];
    mainProgram = "omd";
  };
})
