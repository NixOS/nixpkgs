{
  lib,
  buildFishPlugin,
  fetchFromGitHub,
  git,
  fishtape_3,
  nix-update-script,
}:
buildFishPlugin (finalAttrs: {
  pname = "pure";
  version = "4.19.4";

  src = fetchFromGitHub {
    owner = "pure-fish";
    repo = "pure";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gGRmQSSP8PkCtiov2x4qHDlPEVw3ksvO/za41DZY3+A=";
  };

  nativeCheckInputs = [ git ];
  checkPlugins = [ fishtape_3 ];

  postPatch = ''
    # fish 4.10 prints the mode prompt without the trailing space
    substituteInPlace tests/_pure_prompt_vimode.test.fish \
      --replace-fail "'[N] '" "'[N]'"
  '';
  checkPhase = ''
    rm tests/pure_tools_installer.test.fish
    rm tests/_pure_uninstall.test.fish

    fishtape tests/*.test.fish
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Pretty, minimal and fast Fish prompt, ported from zsh";
    homepage = "https://github.com/pure-fish/pure";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
