{
  lib,
  mkCoqDerivation,
  single ? false,
  unstable ? false,
  coq,
  equations,
  ExtLib,
  stdlib,
  version ? null,
}@args:

let
  repo = "metarocq";
  owner = "MetaRocq";
  # Temporary 9.1 snapshot for CertiRocq and vochecker until the next release.
  snapshot = "unstable-2026-12-15";
  defaultVersion =
    let
      case = case: out: { inherit case out; };
    in
    if unstable then
      lib.switch coq.coq-version [ (case "9.1" snapshot) ] null
    else
      lib.switch coq.coq-version [
        (case "9.2" "1.5.1-9.2")
        (case "9.1" "1.5.1-9.1")
        (case "9.0" "1.4-9.0.1")
      ] null;
  release = {
    "1.4-9.0".hash = "sha256-5QecDAMkvgfDPZ7/jDfnOgcE+Eb1LTAozP7nz6nkuxg=";
    "1.4-9.0.1".hash = "sha256-zMUd2A6EG0LYK3L9ABQvS/Et4MDpSmf3Pxd9+IPNYkI=";
    "1.4-9.1".hash = "sha256-v6jFvUavIzyb/e6ytAaZjxQLFM9uW9TDUB77yRO74eE=";
    "1.4.1-9.1".hash = "sha256-tzoAWX74lg7pArGVP11QBvDRKMvmGxXvrf3+1E3Y4DI=";
    "1.5.1-9.1".hash = "sha256-0iFnSzfbufn2XhJ8EPyWu3KIiHYwxfMVQa2KT6GSR7s=";
    "1.5.1-9.2".hash = "sha256-sinpbes0dEg2dGueu90ckY+qoyzeUS0uG6RrozHN86E=";
    ${snapshot} = {
      rev = "0c4d8c6be4b04337bc56d721eaeb44c0a689a8ab";
      hash = "sha256-xH2BUExPEdfZqG5spVz40jvtNUuqzOTw6DZRuIoPXbc=";
    };
  };
  releaseRev = v: "v${v}";
  usesDune = v: v != null && (v == "dev" || v == snapshot || lib.versions.isGt "1.5.1-9.2" v);

  # list of core metarocq packages and their dependencies
  packages = {
    "utils" = [ ];
    "common" = [ "utils" ];
    "template" = [ "common" ];
    "pcuic" = [ "common" ];
    "safechecker" = [ "pcuic" ];
    "template-pcuic" = [
      "template"
      "pcuic"
    ];
    "erasure" = [
      "safechecker"
      "template-pcuic"
    ];
    "quotation" = [
      "template"
      "pcuic"
      "template-pcuic"
    ];
    "safechecker-plugin" = [
      "template-pcuic"
      "safechecker"
    ];
    "erasure-plugin" = [
      "template-pcuic"
      "erasure"
    ];
    "translations" = [ "template" ];
    "all" = [
      "safechecker-plugin"
      "erasure-plugin"
      "translations"
      "quotation"
    ];
  };

  template-pcuic = metarocq_ "template-pcuic";
  template-rocq = metarocq_ "template";
  commonInputs = [
    equations
    ExtLib
    stdlib
    coq.ocamlPackages.zarith
    coq.ocamlPackages.stdlib-shims
  ];

  metarocq_ =
    package:
    let
      metarocq-deps = lib.optionals (package != "single") (map metarocq_ packages.${package});
      pkgpath =
        if package == "single" then
          "./"
        else if package == "template" then
          "./template-rocq"
        else
          "./${package}";
      pname = if package == "all" then "metarocq" else "metarocq-${package}";
      pkgallMake = ''
        mkdir all
        echo "all:" > all/Makefile
        echo "install:" >> all/Makefile
      '';
      derivation = mkCoqDerivation (
        {
          inherit
            version
            pname
            defaultVersion
            release
            releaseRev
            repo
            owner
            ;
          opam-name = "rocq-metarocq-" + package;

          mlPlugin = true;
          propagatedBuildInputs = commonInputs ++ metarocq-deps;

          useDuneifVersion = usesDune;

          meta = {
            homepage = "https://metarocq.github.io/";
            license = lib.licenses.mit;
            maintainers = with lib.maintainers; [ cohencyril ];
          };
        }
        // lib.optionalAttrs (package != "single") {
          passthru = lib.mapAttrs (package: deps: metarocq_ package) packages;
        }
      );
      patched-derivation1 = derivation.overrideAttrs (
        o:
        lib.optionalAttrs (o.version != null && !usesDune o.version) {
          patchPhase = ''
            patchShebangs ./configure.sh
            patchShebangs ./template-rocq/update_plugin.sh
            patchShebangs ./template-rocq/gen-src/to-lower.sh
            patchShebangs ./safechecker-plugin/clean_extraction.sh
            patchShebangs ./erasure-plugin/clean_extraction.sh
            echo "CAMLFLAGS+=-w -60 # Unused module" >> ./safechecker/Makefile.plugin.local
            sed -i -e 's/mv $i $newi;/mv $i tmp; mv tmp $newi;/' ./template-rocq/gen-src/to-lower.sh ./safechecker-plugin/clean_extraction.sh ./erasure-plugin/clean_extraction.sh
          '';
          configurePhase =
            lib.optionalString (package == "all") pkgallMake
            + ''
              touch ${pkgpath}/metarocq-config
            ''
            +
              lib.optionalString
                (lib.elem package [
                  "erasure"
                  "template-pcuic"
                  "quotation"
                  "safechecker-plugin"
                  "erasure-plugin"
                  "translations"
                ])
                ''
                  echo  "-I ${template-rocq}/lib/coq/${coq.coq-version}/user-contrib/MetaRocq/Template/" > ${pkgpath}/metarocq-config
                ''
            + lib.optionalString (package == "single") ''
              ./configure.sh local
            '';
          preBuild = ''
            cd ${pkgpath}
          '';
        }
      );
      patched-derivation2 = patched-derivation1.overrideAttrs (
        o:
        if !usesDune o.version then
          { }
        else if package == "all" then
          # rocq-metarocq.opam no longer includes quotation or separate plugin packages.
          {
            propagatedBuildInputs =
              commonInputs
              ++ map metarocq_ [
                "safechecker"
                "erasure"
                "translations"
              ];
          }
        else
          lib.optionalAttrs
            (lib.elem package [
              "safechecker"
              "erasure"
            ])
            {
              propagatedBuildInputs = o.propagatedBuildInputs ++ [ template-pcuic ];
            }
      );
      patched-derivation3 = patched-derivation2.overrideAttrs (
        o:
        lib.optionalAttrs
          (
            lib.elem package [
              "safechecker-plugin"
              "erasure-plugin"
              "all"
            ]
            && usesDune o.version
          )
          {
            configurePhase = ''
              echo no configuration
            '';
            buildPhase = ''
              echo building nothing
            '';
            installPhase = ''
              echo installing nothing
              # Make an output directory rather than a file, so this is more friendly to buildEnv
              mkdir $out
            '';
          }
      );
    in
    patched-derivation3;
in
metarocq_ (if single then "single" else "all")
