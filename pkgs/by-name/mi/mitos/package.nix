{
  lib,
  linkFarm,
  symlinkJoin,
  makeBinaryWrapper,
  stdenv,
  helix,
  git,
  mitos-unwrapped,
  tree-sitter,
  pkgs,
  lockedGrammars ? lib.importJSON ./grammars.json,
  grammarsOverlay ? null,
}:

let
  defaultGrammarsOverlay = lib.composeManyExtensions [
    (
      final: prev:
      # perl is already fixed in the revision mitos pins
      lib.filterAttrs (k: _: k != "tree-sitter-perl") (helix.defaultGrammarsOverlay final prev)
    )
    (
      final: prev:
      # not packaged in nixpkgs yet, built straight from grammars.json
      lib.mapAttrs' (
        language: locked:
        lib.nameValuePair "tree-sitter-${language}" (
          tree-sitter.buildGrammar {
            inherit language;
            version = lib.sources.shortRev locked.nurl.args.rev;
            src = pkgs.${locked.nurl.fetcher} locked.nurl.args;
            location = locked.subpath;
          }
        )
      ) (lib.filterAttrs (name: _: !(prev ? "tree-sitter-${name}")) lockedGrammars)
      // {
        # already fixed in the revision mitos pins
        tree-sitter-tlaplus = prev.tree-sitter-tlaplus.overrideAttrs { dontPatch = true; };
        # GCC >= 16 miscompiles the scanner (strict aliasing), segfaults on any html tag
        # https://github.com/themixednuts/tree-sitter-htmlx/pull/2
        tree-sitter-svelte = prev.tree-sitter-svelte.overrideAttrs (old: {
          env = old.env // {
            CFLAGS = "${old.env.CFLAGS} -fno-strict-aliasing";
          };
        });
      }
      # bindings/swift has case-colliding dirs that merge on Darwin
      //
        lib.mapAttrs'
          (
            language: hash:
            lib.nameValuePair "tree-sitter-${language}" (
              prev."tree-sitter-${language}".overrideAttrs {
                src = pkgs.${lockedGrammars.${language}.nurl.fetcher} (
                  lockedGrammars.${language}.nurl.args
                  // {
                    inherit hash;
                    postFetch = "rm -rf $out/bindings/swift";
                  }
                );
              }
            )
          )
          {
            gdscript = "sha256-w6o4tzIGa2G9/n/91o515o171y/UabPg/BUoZKpAw28=";
            rpmspec = "sha256-vi97XmkPccUYI8Gh4tZ+xVkTNhXhOSDAsDqrOWUUQ0w=";
          }
    )
  ];

  # helix's grammar builds, pinned to mitos' revisions
  grammars =
    (helix.override {
      inherit lockedGrammars;
      grammarsOverlay = lib.defaultTo defaultGrammarsOverlay grammarsOverlay;
    }).passthru.tree-sitter-grammars;

  # mitos loads grammars/<exact languages.toml name>, and expects .dylib on Darwin
  grammarsRuntime = linkFarm "mitos-grammars" (
    lib.mapAttrs' (
      language: locked:
      lib.nameValuePair "grammars/${locked.name}${stdenv.hostPlatform.extensions.sharedLibrary}" "${
        grammars."tree-sitter-${language}"
      }/parser"
    ) lockedGrammars
  );
in

symlinkJoin {
  pname = "mitos";
  inherit (mitos-unwrapped) version;

  __structuredAttrs = true;
  strictDeps = true;

  paths = [ mitos-unwrapped ];
  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    wrapProgram $out/bin/ms \
      --set-default MITOS_RUNTIME "${grammarsRuntime}" \
      --suffix PATH : ${lib.makeBinPath [ git ]}
  '';

  passthru = {
    runtime = grammarsRuntime;
    tree-sitter-grammars = grammars;
    inherit defaultGrammarsOverlay;
    updateScript = [
      helix.passthru.updateSh
      "mitos"
    ];
  };

  meta = {
    inherit (mitos-unwrapped.meta)
      description
      homepage
      changelog
      license
      mainProgram
      maintainers
      ;
  };
}
