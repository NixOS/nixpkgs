{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  gitMinimal,
  versionCheckHook,
  libgit2,
  nix-update-script,
  oniguruma,
  pkg-config,
  ps,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tuicr";
  version = "0.32.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "agavra";
    repo = "tuicr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-up8H4YDc+IDfdeSHzu+shz/TopuWBNGd3aAtrjj/VJc=";
  };

  cargoHash = "sha256-9jWTp8sU3U6W3jpDLnx+ExtRu+htmZ7TFFAyybT4aU0=";

  buildInputs = [
    aws-lc
    libgit2
    oniguruma
  ];

  nativeBuildInputs = [ pkg-config ];

  nativeCheckInputs = [
    gitMinimal
    ps
  ];

  checkFlags = [
    # expects to be run inside the upstream git repository
    "--skip=should_return_no_changes_for_clean_repo"
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Review AI-generated diffs like a GitHub pull request, right from your terminal";
    homepage = "https://tuicr.dev";
    changelog = "https://github.com/agavra/tuicr/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Br1ght0ne ];
    mainProgram = "tuicr";
  };
})
