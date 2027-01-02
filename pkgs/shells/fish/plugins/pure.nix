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
  version = "4.19.5";

  src = fetchFromGitHub {
    owner = "pure-fish";
    repo = "pure";
    tag = "v${finalAttrs.version}";
    hash = "sha256-53rE4vh9cNXYUmDIWFrz5IbTV0J/Vx8B+re3F660Hlg=";
  };

  nativeCheckInputs = [ git ];
  checkPlugins = [ fishtape_3 ];

  postPatch = ''
    substituteInPlace tests/_pure_prompt_vimode.test.fish \
      --replace-fail "'[N] '(set_color normal)" "'[N]'(set_color --reset)"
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
