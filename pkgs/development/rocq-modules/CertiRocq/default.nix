{
  lib,
  callPackage,
  mkRocqDerivation,
  rocq-core,
  clang,
  gmp,
  compcert,
  wasmcert,
  metarocq-unstable,
  vochecker,
  ExtLib,
  version ? null,
}:

let
  repo = "certirocq";
  owner = "CertiRocq";
  defaultVersion =
    let
      case = rocq: cc: wc: out: {
        cases = [
          rocq
          cc
          wc
        ];
        inherit out;
      };
    in
    lib.switch
      [
        rocq-core.rocq-version
        compcert.version
        wasmcert.version
      ]
      [
        (case "9.1" "3.18" (lib.versions.isGe "2.2.2") "unstable-2026-12-18")
      ]
      null;

  release."unstable-2026-12-18" = {
    # Combine CertiRocq/certirocq#310 (split packages) and #314 (CompCert 3.18).
    owner = "womeier";
    rev = "82b2f08ca89b9da44a8ef316b8e62a085fe10380";
    hash = "sha256-oNdxkCOipfRy4gTsWT5Ij1xm3Ykr641Q/Wcgenigy00=";
  };
  releaseRev = v: "v${v}";

  # CertiRocq packages and their dependencies.
  packages = {
    core = {
      pname = "CertiRocq";
      description = "A Verified Compiler for Gallina, Written in Gallina";
      deps = [ ];
    };
    vanilla = {
      pname = "CertiRocq-vanilla";
      description = "CertiRocq's plugin extracted without optimizations, used to bootstrap it";
      deps = [ "core" ];
    };
    compiler = {
      pname = "CertiRocqc";
      description = "CertiRocq compiled with itself";
      deps = [
        "core"
        "vanilla"
      ];
    };
    checker = {
      pname = "CertiRocqchk";
      description = "MetaRocq's type checker compiled with CertiRocq";
      deps = [
        "core"
        "vanilla"
      ];
    };
    cli = {
      pname = "CertiRocq-cli";
      description = "The certirocq command: compile, check and evaluate Rocq definitions with the bootstrapped CertiRocq compiler and checker";
      deps = [
        "core"
        "compiler"
        "checker"
      ];
    };
    voreader-plugin = {
      pname = "voreader-plugin";
      description = "The verified quoter of the certirocq command: the reader of .vo files, compiled by CertiRocq";
      deps = [
        "core"
        "cli"
      ];
    };
  };

  certirocq_ =
    package:
    let
      inherit (packages.${package}) pname description deps;
      # Dune resolves CertiRocq from the first matching directory, before plugins
      # that install only subdirectories of the same namespace.
      certirocq-deps = map certirocq_ deps;
      opam-name = "rocq-${lib.toLower pname}";
    in
    mkRocqDerivation (
      {
        inherit
          pname
          version
          defaultVersion
          release
          releaseRev
          repo
          owner
          opam-name
          ;
        useDune = true;
        propagatedBuildInputs =
          certirocq-deps
          ++ lib.optionals (package == "core") [
            gmp
            wasmcert
            compcert
            ExtLib
            metarocq-unstable.erasure
            metarocq-unstable.safechecker
          ]
          ++ lib.optional (package == "voreader-plugin") vochecker;
        passthru =
          lib.mapAttrs (name: _: certirocq_ name) (removeAttrs packages [ "voreader-plugin" ])
          // lib.optionalAttrs (package == "core") {
            tests.voreader-plugin = certirocq_ "voreader-plugin";
          };

        meta = {
          inherit description;
          maintainers = with lib.maintainers; [
            womeier
            _4ever2
          ];
          license = lib.licenses.mit;
        };
      }
      // lib.optionalAttrs (package == "core") {
        # The plugin invokes clang when compiling generated C in downstream projects.
        propagatedNativeBuildInputs = [ clang ];
      }
      // lib.optionalAttrs (package == "cli") {
        buildInputs = [ rocq-core.ocamlPackages.cmdliner ];
        # The executable has no coq/user-contrib tree for mkRocqDerivation to relocate.
        installPhase = ''
          runHook preInstall
          dune install --prefix=$out --libdir "$OCAMLFIND_DESTDIR" ${opam-name}
          runHook postInstall
        '';
      }
    );
in
if version == "0.9.1+9.1" then
  callPackage ./legacy.nix {
    inherit compcert wasmcert;
  }
else
  certirocq_ "core"
