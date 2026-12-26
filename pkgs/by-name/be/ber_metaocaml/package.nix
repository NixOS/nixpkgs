{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  ncurses,
  libx11,
  xorgproto,
  buildEnv,
  useX11 ? stdenv.hostPlatform.isx86,
}:

let
  x11deps = [
    libx11
    xorgproto
  ];
  inherit (lib) optionals;

  baseOcamlBranch = "5.3";
  baseOcamlVersion = "${baseOcamlBranch}.0";
  metaocamlPatch = "153";
in

stdenv.mkDerivation rec {
  pname = "ber-metaocaml";
  version = metaocamlPatch;

  src = fetchurl {
    url = "https://caml.inria.fr/pub/distrib/ocaml-${baseOcamlBranch}/ocaml-${baseOcamlVersion}.tar.gz";
    sha256 = "sha256-IsHdneIb9Dti0ZCQQftfrWSJBSJ79pVQpqa+8x5lTzg=";
  };

  metaocaml = fetchurl {
    url = "https://okmij.org/ftp/ML/ber-metaocaml-${metaocamlPatch}.tar.gz";
    sha256 = "sha256-zN4C+ZKpPyT87U9wba8D475K6NWOotSYdd67D+1LSlI=";
  };

  x11env = buildEnv {
    name = "x11env";
    paths = x11deps;
  };
  x11lib = "${x11env}/lib";
  x11inc = "${x11env}/include";

  prefixKey = "-prefix ";
  configureFlags = optionals useX11 [ "--enable-flambda" ];

  dontStrip = true;
  strictDeps = true;
  __structuredAttrs = true;
  buildInputs = [
    bashNonInteractive # Shebang of metaocamlmktop
    ncurses
  ]
  ++ optionals useX11 x11deps;

  postConfigure = ''
    tar -xvzf $metaocaml
    cd ${pname}-${version}
    make patch
    cd ..
  '';

  buildPhase = ''
    make world

    make bootstrap
    make opt.opt
    make -i install
    make installopt
    mkdir -p $out/include
    ln -sv $out/lib/ocaml/caml $out/include/caml
    cd ${pname}-${version}
    make all
  '';

  installPhase = ''
    make install
    make install.opt
  '';

  checkPhase = ''
    cd ${pname}-${version}
    make test
    make test-compile
    make test-native
    cd ..
  '';

  passthru = {
    nativeCompilers = true;
  };

  meta = {
    description = "Multi-Stage Programming extension for OCaml";
    homepage = "https://okmij.org/ftp/ML/MetaOCaml.html";
    license = with lib.licenses; [
      # compiler
      qpl # library
      lgpl2
    ];
    maintainers = with lib.maintainers; [ thoughtpolice ];

    branch = baseOcamlBranch;
    platforms = with lib.platforms; linux ++ darwin;
    broken = stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isMips;

    longDescription = ''
      A simple extension of OCaml with the primitive type of code values, and
      three basic multi-stage expression forms: Brackets, Escape, and Run.
    '';
  };
}
