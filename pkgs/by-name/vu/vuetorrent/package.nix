{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "vuetorrent";
  version = "2.38.0";

  src = fetchFromGitHub {
    owner = "VueTorrent";
    repo = "VueTorrent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KNTHLXYixJRt2GAIWj4dDD3GPnkMMXAm49kJtBT0I7E=";
  };

  npmDepsHash = "sha256-wg+sr4e0F5vczUKPQlU2Md4smpFxtoTBSRMrDTzqkAQ=";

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
