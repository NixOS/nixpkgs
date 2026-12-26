{
  haskellPackages,
  fetchFromGitHub,
  lib,
  stdenv,
  fetchpatch,
  # the following are non-haskell dependencies
  makeWrapper,
  which,
  buildNpmPackage,
  maude,
  graphviz-nox,
  glibcLocales,
}:

let
  inherit (haskellPackages) mkDerivation;

  version = "1.12.0";
  src = fetchFromGitHub {
    owner = "tamarin-prover";
    repo = "tamarin-prover";
    tag = version;
    hash = "sha256-yXJIJENygr/lmkrVap4ohb8Pua4kri+yaD/Dy0Hpwn4=";
  };

  # tamarin has its own dependencies, but they're kept inside the repo,
  # no submodules. this factors out the common metadata among all derivations
  common = pname: src: {
    inherit pname version src;

    license = lib.licenses.gpl3;
    homepage = "https://tamarin-prover.github.io";
    description = "Security protocol verification in the symbolic model";
    maintainers = [ ];
    hydraPlatforms = lib.platforms.linux; # maude is broken on darwin
  };

  # tamarin use symlinks to the LICENSE and Setup.hs files, so for these sublibraries
  # we set the patchPhase to fix that. otherwise, cabal cries a lot.
  replaceSymlinks = ''
    cp --remove-destination ${src}/LICENSE .;
    cp --remove-destination ${src}/Setup.hs .;
  '';

  tamarin-prover-utils = mkDerivation (
    common "tamarin-prover-utils" (src + "/lib/utils")
    // {
      postPatch = replaceSymlinks;
      libraryHaskellDepends = with haskellPackages; [
        base64-bytestring
        blaze-builder
        list-t
        dlist
        exceptions
        fclabels
        haskellPackages.graphviz
        safe
        SHA
        split
        syb
      ];
    }
  );

  tamarin-prover-term = mkDerivation (
    common "tamarin-prover-term" (src + "/lib/term")
    // {
      postPatch = replaceSymlinks;
      libraryHaskellDepends =
        (with haskellPackages; [
          attoparsec
          HUnit
        ])
        ++ [ tamarin-prover-utils ];
    }
  );

  tamarin-prover-theory = mkDerivation (
    common "tamarin-prover-theory" (src + "/lib/theory")
    // {
      postPatch = replaceSymlinks;
      doHaddock = false; # broken
      libraryHaskellDepends =
        (with haskellPackages; [
          aeson
          aeson-pretty
          parallel
          uniplate
          regex-pcre-builtin
          regex-posix
          split
        ])
        ++ [
          tamarin-prover-utils
          tamarin-prover-term
        ];
    }
  );

  tamarin-prover-sapic = mkDerivation (
    common "tamarin-prover-sapic" (src + "/lib/sapic")
    // {
      postPatch = "cp --remove-destination ${src}/LICENSE .";
      doHaddock = false; # broken
      libraryHaskellDepends =
        (with haskellPackages; [
          raw-strings-qq
        ])
        ++ [ tamarin-prover-theory ];
    }
  );

  tamarin-prover-accountability = mkDerivation (
    common "tamarin-prover-accountability" (src + "/lib/accountability")
    // {
      postPatch = "cp --remove-destination ${src}/LICENSE .";
      doHaddock = false; # broken
      libraryHaskellDepends =
        (with haskellPackages; [
          raw-strings-qq
        ])
        ++ [
          tamarin-prover-utils
          tamarin-prover-term
          tamarin-prover-theory
        ];
    }
  );

  tamarin-prover-export = mkDerivation (
    common "tamarin-prover-export" (src + "/lib/export")
    // {
      postPatch = "cp --remove-destination ${src}/LICENSE .";
      doHaddock = false; # broken
      libraryHaskellDepends = [
        tamarin-prover-utils
        tamarin-prover-term
        tamarin-prover-theory
        tamarin-prover-sapic
      ];
    }
  );

  tamarin-frontend = buildNpmPackage {
    pname = "tamarin-frontend";
    inherit version src;

    sourceRoot = "source/frontend";

    npmDepsHash = "sha256-GJiOCyTUfseZXd5WU018MKjxvrc+UOr7l7ZZSpzCS54=";

    installPhase = ''
      mkdir -p $out
      cp dist/* $out/
    '';
  };

in
mkDerivation (
  common "tamarin-prover" src
  // {
    patches = [
      (fetchpatch {
        name = "fix-build-with-ghc-9.8+";
        url = "https://github.com/tamarin-prover/tamarin-prover/commit/601373756286a55a2b206b903d4f9829e4e254fd.patch";
        hash = "sha256-sv7KZa9+s2ZlLcV3xl1E1ihJ/Ybj4crG9m7gfrpvW+Q=";
      })
    ];

    isLibrary = false;
    isExecutable = true;

    # strip out unneeded deps manually
    doHaddock = false;
    enableSharedExecutables = false;
    postFixup = "rm -rf $out/lib $out/nix-support $out/share/doc";

    preBuild = ''
      cp ${tamarin-frontend}/*.js data/js/
      cp ${tamarin-frontend}/*.css data/css/
    '';

    # wrap the prover to be sure it can find maude, sapic, etc
    executableToolDepends = [
      makeWrapper
      which
      maude
      graphviz-nox
    ];
    postInstall = ''
      wrapProgram $out/bin/tamarin-prover \
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      --set LOCALE_ARCHIVE "${glibcLocales}/lib/locale/locale-archive" \
    ''
    + ''
        --prefix PATH : ${
          lib.makeBinPath [
            which
            maude
            graphviz-nox
          ]
        }
      # so that the package can be used as a vim plugin to install syntax coloration
      install -Dt $out/share/vim-plugins/tamarin-prover/syntax/ etc/syntax/spthy.vim
      install etc/filetype.vim -D $out/share/vim-plugins/tamarin-prover/ftdetect/tamarin.vim
      mkdir -p $out/share/nvim
      ln -s $out/share/vim-plugins/tamarin-prover $out/share/nvim/site
      # Emacs SPTHY major mode
      install -Dt $out/share/emacs/site-lisp etc/spthy-mode.el
    '';

    checkPhase = "./dist/build/tamarin-prover/tamarin-prover test";

    executableHaskellDepends =
      (with haskellPackages; [
        binary-instances
        binary-orphans
        blaze-html
        conduit
        file-embed
        gitrev
        http-types
        resourcet
        shakespeare
        threads
        wai
        warp
        yesod-core
        yesod-static
      ])
      ++ [
        tamarin-prover-utils
        tamarin-prover-sapic
        tamarin-prover-accountability
        tamarin-prover-export
        tamarin-prover-term
        tamarin-prover-theory
      ];
  }
)
