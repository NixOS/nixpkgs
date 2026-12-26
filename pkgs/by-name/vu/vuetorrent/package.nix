{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "vuetorrent";
  version = "2.40.0";

  src = fetchFromGitHub {
    owner = "VueTorrent";
    repo = "VueTorrent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dl2na302m0rHHDtf8FkS1l4xWlygJxp5OhHBW3Wu1b4=";
  };

  npmDepsHash = "sha256-ImMz1JvfOuLcbp+ynlwz4TpMOsMqj+iqUkXNjeLH0Cc=";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r vuetorrent $out/share/vuetorrent

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Full-featured BitTorrent client written in Vue";
    homepage = "https://github.com/VueTorrent/VueTorrent";
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      redxtech
      yarn
    ];
  };
})
