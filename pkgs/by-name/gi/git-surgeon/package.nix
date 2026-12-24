{
  lib,
  fetchFromGitHub,
  rustPlatform,
  gitMinimal,
  installAgentSkills,
  nix-update-script,
  python3,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-surgeon";
  version = "0.1.17";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "raine";
    repo = "git-surgeon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SeXHYZwhwvkYxFHW694Cp1VKKeehxgOdfKqShuPI7M4=";
  };

  cargoHash = "sha256-PbhASsdDxmVcIzV+oHIbpX70zjSeNvkwGcbhQRi88rE=";

  # Nix manages updates; permit an explicit opt-in to update notices.
  patches = [ ./disable-automatic-update-check.patch ];

  nativeBuildInputs = [ installAgentSkills ];

  # At runtime, use the Git on PATH so users can choose their own Git.
  # gitMinimal is only needed for the integration tests.
  nativeInstallCheckInputs = [
    versionCheckHook
    gitMinimal
    (python3.withPackages (p: [
      p.pytest
      p.pytest-xdist
    ]))
  ];

  doInstallCheck = true;

  postInstallCheck = ''
    # The tests assume Git initializes repositories with a main branch.
    GIT_CONFIG_GLOBAL=$(mktemp)
    export GIT_CONFIG_GLOBAL
    git config --global init.defaultBranch main

    # Test the installed binary instead of compiling a separate debug build.
    substituteInPlace tests/conftest.py \
      --replace-fail \
        'return Path(__file__).parent.parent / "target" / "debug" / "git-surgeon"' \
        "return Path(\"$out/bin/git-surgeon\")"
    pytest tests/ -x -n "$NIX_BUILD_CORES"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Git primitives for autonomous coding agents";
    homepage = "https://github.com/raine/git-surgeon";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jhol ];
    mainProgram = "git-surgeon";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
