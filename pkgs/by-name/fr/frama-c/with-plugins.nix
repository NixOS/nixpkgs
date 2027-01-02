{
  lib,
  stdenv,
  makeBinaryWrapper,
  frama-c,
  why3,
  ocamlPackages,
  callPackage,
}:

{
  plugins ? [ ],
  provers ? [ ],
}:

let
  why3WithProvers = why3.withProvers provers;

  duneDirLocations =
    let
      mkLocations =
        p:
        let
          loc = lib.getOutput "dev" p + "/lib/ocaml/${ocamlPackages.ocaml.version}/site-lib/frama-c";
        in
        "frama-c:lib:" + loc + ":frama-c:libexec:" + loc;
    in
    lib.concatStringsSep ":" (map mkLocations plugins);

  ocamlPath =
    lib.makeSearchPathOutput "dev" "lib/ocaml/${ocamlPackages.ocaml.version}/site-lib"
      plugins;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "${frama-c.pname}-with-plugins";
  inherit (frama-c) version meta;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ makeBinaryWrapper ];
  buildInputs = [
    frama-c
    why3WithProvers
  ]
  ++ plugins
  ++ provers;

  makeWrapperArgs = [
    "--set"
    "WHY3CONFIG"
    "${why3WithProvers}/share/why3/why3.conf"
  ]
  ++ lib.optionals (plugins != [ ]) [
    "--prefix"
    "DUNE_DIR_LOCATIONS"
    ":"
    duneDirLocations

    "--prefix"
    "OCAMLPATH"
    ":"
    ocamlPath
  ];

  buildCommand = ''
    mkdir -p "$out/bin"
    makeWrapper "${lib.getExe frama-c}" "$out/bin/frama-c" "''${makeWrapperArgs[@]}"
  '';

  passthru.gui = callPackage ./gui.nix {
    frama-c-bin = finalAttrs.finalPackage;
  };
})
