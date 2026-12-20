{
  lib,
  haskell,
  haskellPackages,
  fetchFromGitHub,
}:

let
  # TODO: Remove when hackage2nix is regenerated and `haskellPackages`
  # contains `hooky`
  hookyDrv =
    { mkDerivation }:
    mkDerivation {
      pname = "hooky";
      version = "1.0.10";

      src = fetchFromGitHub {
        owner = "brandonchinn178";
        repo = "hooky";
        rev = "dc8782d851a5ff9f8ea5492ee35995e96eac2b4c";
        hash = "sha256-0s3liyLLoDnzQ8iuMa9LucClkKS3WSxRnzHOuJY6/g4=";
      };

      isLibrary = true;
      isExecutable = true;
      libraryHaskellDepends = with haskellPackages; [
        base
        ansi-terminal
        bytestring
        concurrent-output
        containers
        data-default
        deepseq
        directory
        file-io
        filepath
        Glob
        kdl-hs
        os-string
        process
        scientific
        text
        time
        unliftio
      ];
      executableHaskellDepends = with haskellPackages; [
        base
        containers
        directory
        file-io
        filepath
        optparse-applicative
        process
        text
        unliftio
      ];
      testHaskellDepends = with haskellPackages; [
        base
        data-default
        directory
        filepath
        process
        skeletest
        temporary
        text
        unliftio
      ];
      doCheck = false;

      homepage = "https://github.com/brandonchinn178/hooky";
      description = "A minimal git hooks manager.";
      maintainers = with lib.maintainers; [ brandonchinn178 ];
      license = lib.licenses.bsd3;
      mainProgram = "hooky";
    };

  haskellPackagesForHooky = haskellPackages.override {
    overrides = final: prev: {
      hooky = final.callPackage hookyDrv { };

      # Contains a bug fix that is easily triggerable by hooky. Could be used
      # by other packages too, but kept local to hooky until it's merged
      # upstream.
      concurrent-output =
        let
          rev = "a40a4d16e7836b56a682779c1ac6882739ba6a9b";
        in
        haskell.lib.compose.overrideSrc {
          version = "${prev.concurrent-output.version}-fork-${rev}";
          src = fetchFromGitHub {
            owner = "brandonchinn178";
            repo = "concurrent-output";
            inherit rev;
            hash = "sha256-tom9+n6VYTzhf4XlIsUlgZz4yfa8Pe45oSiiwEevrsI=";
          };
        } prev.concurrent-output;
    };
  };
in

haskell.lib.compose.justStaticExecutables haskellPackagesForHooky.hooky
