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
        (case "9.1" (lib.versions.isGe "3.17") (lib.versions.isGe "2.2.2") "unstable-2026-12-18")
      ]
      null;

  release."unstable-2026-12-18" = {
    # Use the split-package fix until it lands upstream.
    owner = "womeier";
    rev = "1fd74160552f33f09f05815071715b356179e84f";
    hash = "sha256-TXv1XzgLVFV1b2LBTmtFHz4QA8fVe96o/eO6KsmQu3c=";
  };
  releaseRev = v: "v${v}";

  # CertiRocq packages and their dependencies.
  packages = {
    core = [ ];
    vanilla = [ "core" ];
    compiler = [ "vanilla" ];
    checker = [ "vanilla" ];
    cli = [
      "compiler"
      "checker"
    ];
    voreader-plugin = [ "cli" ];
  };

  packageInfo = {
    core = {
      pname = "CertiRocq";
      description = "Verified compiler for Rocq, optimized plugin and C runtime";
    };
    vanilla = {
      pname = "CertiRocq-vanilla";
      description = "CertiRocq plugin extracted without optimizations";
    };
    compiler = {
      pname = "CertiRocqc";
      description = "Bootstrapped CertiRocq compiler";
    };
    checker = {
      pname = "CertiRocqchk";
      description = "Bootstrapped CertiRocq checker";
    };
    cli = {
      pname = "CertiRocq-cli";
      description = "Command-line interface to the CertiRocq compiler and checker";
    };
    voreader-plugin = {
      pname = "voreader-plugin";
      description = "Verified Rocq .vo reader compiled by CertiRocq";
    };
  };

  certirocq_ =
    package:
    let
      certirocq-deps = map certirocq_ packages.${package};
      inherit (packageInfo.${package}) pname description;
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
