{
  lib,
  stdenv,
  bundler,
  bundlerEnv,
  bundlerUpdateScript,
  makeBinaryWrapper,
  ruby_4_0,
  imagemagick,
}:

let
  # This package requires Ruby >= 4.0
  ruby = ruby_4_0;

  version = (import ./gemset.nix).trmnl_preview.version;

  rubyEnv = bundlerEnv {
    name = "trmnlp-gems-${version}";
    gemdir = ./.;
    inherit ruby;
  };
in
stdenv.mkDerivation {
  pname = "trmnlp";
  inherit version;

  __structuredAttrs = true;

  strictDeps = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  dontUnpack = true;

  # Wrap the binstub in place rather than with `wrapProgram` to prevent the
  # program from referring to itself as `.trmnlp-wrapped`.
  installPhase = ''
    runHook preInstall

    makeBinaryWrapper ${rubyEnv}/bin/trmnlp $out/bin/trmnlp \
      --prefix PATH : ${lib.makeBinPath [ imagemagick ]}

    runHook postInstall
  '';

  passthru = {
    inherit rubyEnv;
    updateScript =
      (bundlerUpdateScript.override {
        bundler = bundler.override { inherit ruby; };
      })
        "trmnlp";
  };

  meta = {
    description = "Self-hosted web server to develop and preview TRMNL plugins";
    longDescription = ''
      trmnlp is a local web server that eases development and sharing of TRMNL
      plugins. It renders Liquid templates using the TRMNL Design System,
      watches the filesystem for changes, and can push plugins to a TRMNL
      device. Rendering previews as PNG images additionally requires a
      Chromium-based browser and a matching chromedriver on PATH.
    '';
    homepage = "https://github.com/usetrmnl/trmnlp";
    changelog = "https://github.com/usetrmnl/trmnlp/blob/master/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "trmnlp";
    maintainers = with lib.maintainers; [ j0hax ];
    inherit (ruby.meta) platforms;
  };
}
