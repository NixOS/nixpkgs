{
  lib,
  ocaml,
  version ?
    if lib.versionAtLeast ocaml.version "5.4" then
      "2.15.2"
    else if lib.versionAtLeast ocaml.version "5.2" then
      "2.15.1"
    else if lib.versionAtLeast ocaml.version "5.1" then
      "2.14.0"
    else
      "0.9",
  fetchurl,
  pkg-config,
  buildDunePackage,
  cstruct,
  dune-configurator,
  fmt,
  optint,
  mdx,
}:

let
  param =
    {
      "0.9" = {
        minimalOCamlVersion = "4.12";
        hash = "sha256-eXWIxfL9UsKKf4sanBjKfr6Od4fPDctVnkU+wjIXW0M=";
      };
      "2.14.0" = {
        minimalOCamlVersion = "5.1.0";
        hash = "sha256-U6B3/ExryC7WLYj1iIUHoXZQluFE56Rf3dwOpux/qIE=";
      };
      "2.15.1" = {
        minimalOCamlVersion = "5.2.0";
        hash = "sha256-j7ivQPKDbOIqjycknQsSI+eQjrAv3U66tWmEIUTdwLE=";
      };
      "2.15.2" = {
        minimalOCamlVersion = "5.2.0";
        hash = "sha256-zJxaSUKEF8DxNxFZ3m8yjvokdyY7NFl+ls0f4B6ePpA=";
      };
    }
    .${version};
in
buildDunePackage (finalAttrs: {
  pname = "uring";
  inherit version;
  inherit (param) minimalOCamlVersion;

  src = fetchurl {
    url = "https://github.com/ocaml-multicore/ocaml-uring/releases/download/v${finalAttrs.version}/uring-${finalAttrs.version}.tbz";
    inherit (param) hash;
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    dune-configurator
  ];

  propagatedBuildInputs = [
    cstruct
    fmt
    optint
  ];

  checkInputs = [
    mdx
  ];

  nativeCheckInputs = [
    mdx.out
  ];

  # Tests use io_uring, which is blocked by Lix's sandbox because it's
  # opaque to seccomp.
  doCheck = false;

  dontStrip = true;

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/ocaml-multicore/ocaml-uring";
    changelog = "https://raw.githubusercontent.com/ocaml-multicore/ocaml-uring/v${finalAttrs.version}/CHANGES.md";
    description = "Bindings to io_uring for OCaml";
    license = with lib.licenses; [
      isc
      mit
    ];
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ toastal ];
  };
})
