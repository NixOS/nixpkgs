{
  stdenv,
  lib,
  bundlerEnv,
  bundlerUpdateScript,
  defaultGemConfig,
  fetchpatch2,
  makeWrapper,
  groff,
  callPackage,
}:
let
  rubyEnv = bundlerEnv {
    name = "ronn-gems";
    gemdir = ./.;
    gemConfig = defaultGemConfig // {
      ronn-ng = _: {
        dontBuild = false;
        patches = [
          # ronn-ng expects Mustache.template_path to be a String, but mustache >= 1.1.3
          # returns an Array.
          # Remove once a ronn-ng release includes https://github.com/apjanke/ronn-ng/pull/138.
          (fetchpatch2 {
            url = "https://github.com/apjanke/ronn-ng/commit/cd5500ae549be0c5a76cfe9f027047eec15eb955.patch?full_index=1";
            includes = [ "lib/ronn/template.rb" ];
            hash = "sha256-Yc0LGtJLCNwujbuS12gQh15Zruwub2FSUAPiib/GWC8=";
          })
        ];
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
