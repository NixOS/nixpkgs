{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  just,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cosmic-theme-bundles";
  version = "0-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "pop-os";
    repo = "cosmic-theme-bundles";
    rev = "c5eb213bb254737c3136c68a6dc32c64269e8c29";
    fetchLFS = true;
    hash = "sha256-aKqgMMtFgx4pU1DzuJwktuVfhEXXK0ogRxS7zUlrFM0=";
  };

  postPatch = ''
    for schema in resources/default_schema/*.Background/v1/base; do
      substituteInPlace "$schema" \
        --replace-fail '/usr/share/backgrounds/cosmic' '${placeholder "out"}/share/backgrounds/cosmic'
    done
  '';

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ just ];

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Theme bundles for the COSMIC Desktop Environment";
    homepage = "https://github.com/pop-os/cosmic-theme-bundles";
    license =
      with lib.licenses;
      AND [
        cc-by-sa-40 # artwork and icon assets
        gpl3Only # theme configuration and scripts
      ];
    teams = [ lib.teams.cosmic ];
    platforms = lib.platforms.linux;
  };
})
