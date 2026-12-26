{
  darwin,
  lib,
  ocamlPackages,
  stdenv,
  fetchFromGitHub,
}:

let
  pname = "alt-ergo";
  version = "2.7.0pre3";

  src = fetchFromGitHub {
    owner = "OCamlPro";
    repo = "alt-ergo";
    rev = "b397333e74443d2779fb3ba28c54407f73e128be";
    hash = "sha256-pdTi1fLfach+U/768j2d3wMs9GbDYWyMIvEBgkTsU0k=";
  };

  postPatch = ''
    substituteInPlace dune-project \
      --replace-fail "(version dev)" "(version ${version})"
  '';
in

# TODO: alt-ergo-smt-float-plugin

let
  alt-ergo-lib = ocamlPackages.buildDunePackage {
    pname = "alt-ergo-lib";
    inherit version src postPatch;
    buildInputs = with ocamlPackages; [ ppx_blob ];
    nativeBuildInputs = with ocamlPackages; [
      crunch
    ];
    propagatedBuildInputs = with ocamlPackages; [
      camlzip
      dolmen_loop
      dune-build-info
      fmt
      ocplib-simplex
      seq
      stdlib-shims
      zarith
    ];
  };
in

ocamlPackages.buildDunePackage {

  inherit
    pname
    version
    src
    postPatch
    ;

  nativeBuildInputs = [
    ocamlPackages.menhir
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.sigtool ];
  propagatedBuildInputs = [
    alt-ergo-lib
  ]
  ++ (with ocamlPackages; [
    cmdliner
    dune-site
  ]);

  outputs = [
    "bin"
    "out"
  ];

  installPhase = ''
    runHook preInstall
    dune install --prefix $bin ${pname}
    mkdir -p $out/lib/ocaml/${ocamlPackages.ocaml.version}/site-lib
    mv $bin/lib/alt-ergo $out/lib/ocaml/${ocamlPackages.ocaml.version}/site-lib/
    runHook postInstall
  '';

  meta = {
    description = "High-performance theorem prover and SMT solver";
    homepage = "https://alt-ergo.ocamlpro.com/";
    license = lib.licenses.ocamlpro_nc;
    maintainers = [ lib.maintainers.thoughtpolice ];
  };
}
