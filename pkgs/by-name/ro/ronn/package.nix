{
  stdenv,
  lib,
  bundlerEnv,
  bundlerUpdateScript,
  defaultGemConfig,
  makeWrapper,
  groff,
  callPackage,
}:
let
  rubyEnv = bundlerEnv {
    name = "ronn-gems";
    gemdir = ./.;
    gemConfig = defaultGemConfig // {
      ronn-ng = attrs: {
        # mustache >= 1.1.3 returns an Array from Mustache.template_path
        dontBuild = false;
        postPatch = ''
          substituteInPlace lib/ronn/template.rb \
            --replace-fail "[Template.template_path]" "Array(Template.template_path)"
        '';
      };
    };
  };
in
stdenv.mkDerivation {
  pname = "ronn";
  version = rubyEnv.gems.ronn-ng.version;

  dontUnpack = true;

  nativeBuildInputs = [
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    makeWrapper ${rubyEnv}/bin/ronn $out/bin/ronn \
      --set PATH ${groff}/bin

    runHook postInstall
  '';

  passthru.updateScript = bundlerUpdateScript "ronn";

  passthru.tests.reproducible-html-manpage = callPackage ./test-reproducible-html.nix { };

  meta = {
    description = "Markdown-based tool for building manpages";
    mainProgram = "ronn";
    homepage = "https://github.com/apjanke/ronn-ng";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      zimbatm
      nicknovitski
    ];
    platforms = rubyEnv.ruby.meta.platforms;
  };
}
