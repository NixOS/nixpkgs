{
  lib,
  stdenv,
  fetchFromGitHub,
  gitUpdater,
  installShellFiles,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liquidprompt";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "liquidprompt";
    repo = "liquidprompt";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vLGbaYp1AFmM2wlVfeYDzZ4DU37ejNroJkam4mzULpU=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
    (python3.withPackages (ps: [
      ps.sphinx
      ps.sphinx-rtd-theme
      ps.sphinxcontrib-spelling
    ]))
  ];

  postPatch = ''
    patchShebangs tools/*.sh
  '';

  buildPhase = ''
    runHook preBuild

    make -C docs man

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -D -m 0444 liquidprompt $out/bin/liquidprompt

    install -D -m 0444 liquidprompt.plugin.zsh \
      $out/share/zsh/plugins/liquidprompt/liquidprompt.plugin.zsh
    install -D -m 0444 liquidprompt \
      $out/share/zsh/plugins/liquidprompt/liquidprompt

    # generate default config file
    mkdir -p $out/share/doc/liquidprompt
    tools/config-from-doc.sh --verbose > $out/share/doc/liquidprompt/liquidpromptrc-dist

    mkdir -p $out/share/liquidprompt
    cp -a themes templates $out/share/liquidprompt/

    mkdir -p $out/share/liquidprompt/contrib
    cp -a contrib/presets $out/share/liquidprompt/contrib/

    installManPage docs/_build/man/liquidprompt.{3,5,7}

    runHook postInstall
  '';

  passthru.updateScript = gitUpdater { };

  meta = {
    description = "Full-featured & carefully designed adaptive prompt for Bash & Zsh";
    homepage = "https://github.com/liquidprompt/liquidprompt";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ gerschtli ];
  };
})
