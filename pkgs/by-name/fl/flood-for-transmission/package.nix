# To use this package, use: `services.transmission.webHome = pkgs.flood-for-transmission;`
{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "flood-for-transmission";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "johman10";
    repo = "flood-for-transmission";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OQm9w3XGQ5BfDf+nzUGTe7HkNXsk/5+k3aozZ/OxO3E=";
  };

  npmDepsHash = "sha256-pAA29TRPRZ5u49q7JqG7VuMIDAxRMVXmQCI2ChRFLxI=";

  strictDeps = true;

  env.VERSION = finalAttrs.src.tag;

  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Flood clone for Transmission";
    homepage = "https://github.com/johman10/flood-for-transmission";
    downloadPage = "https://github.com/johman10/flood-for-transmission/releases";
    changelog = "https://github.com/johman10/flood-for-transmission/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ al3xtjames ];
    platforms = lib.platforms.all;
  };
})
