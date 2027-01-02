{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "z";
  version = "1.12";

  src = fetchFromGitHub {
    owner = "rupa";
    repo = "z";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HpZBhYgaLnF3SNhsx26U0uoXEOkgmw67q6oG1QbHX4E=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ installShellFiles ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 z.sh -t $out/share/z
    # Allow `. z.sh` without a path: bash and zsh search $PATH when sourcing
    mkdir -p $out/bin
    ln -s ../share/z/z.sh $out/bin/z.sh
    installManPage z.1

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Jump to frequently and recently used directories";
    longDescription = ''
      z tracks the directories you use the most and lets you jum to them
      with partial name. It is a shell script that has to be sourced,
      for example by adding following to ~/.bashrc or ~/.zshrc:

      . z.sh
    '';
    homepage = "https://github.com/rupa/z";
    license = with lib.licenses; [ wtfpl ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
