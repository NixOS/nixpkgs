{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "dux-icons";
  version = "2.2.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "duxlabs-dev";
    repo = "dux-icons";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zWdjF1x7T/Oz4GzOBOyqBpu+q7NYyIWInw1fzPGAZac=";
  };

  vendorHash = null;
  subPackages = [ "cmd/dux-icons" ];

  postInstall = ''
    install -Dm644 NOTICE -t $out/share/doc/dux-icons
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Generate a Dux icon theme from a colour palette";
    homepage = "https://github.com/duxlabs-dev/dux-icons";
    changelog = "https://github.com/duxlabs-dev/dux-icons/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    teams = [ lib.teams.duxlabs ];
    mainProgram = "dux-icons";
    platforms = lib.platforms.linux;
  };
})
