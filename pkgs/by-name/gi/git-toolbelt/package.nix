{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bashNonInteractive,
  git,
  fzf,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "git-toolbelt";
  version = "1.12.0";

  src = fetchFromGitHub {
    owner = "nvie";
    repo = "git-toolbelt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xkgLJFm24ZYPQA6hcBT3db1jQD61Mh8t07Zm8l2oVdU=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [
    bashNonInteractive # Shebangs of the git-* scripts
    git
    fzf # needed by git-fixup-with
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 git-* -t "$out"/bin

    for exe in "$out"/bin/*; do
      wrapProgram "$exe" \
        --prefix PATH : "$out"/bin:${lib.makeBinPath (lib.remove bashNonInteractive finalAttrs.buildInputs)}
    done

    runHook postInstall
  '';

  meta = {
    changelog = "https://github.com/nvie/git-toolbelt/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Suite of useful Git commands that aid with scripting or every day command line usage";
    homepage = "https://github.com/nvie/git-toolbelt";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ tomasajt ];
    platforms = lib.platforms.all;
  };
})
