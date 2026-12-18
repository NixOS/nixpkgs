{
  lib,
  fetchFromGitHub,
  buildNavidromeRustPlugin,
}:

buildNavidromeRustPlugin (finalAttrs: {
  pname = "listenbrainz-sync";
  bundleName = "listenbrainz-sync";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "egecelikci";
    repo = "navidrome-listenbrainz-plugin";
    tag = finalAttrs.version;
    hash = "sha256-U3T4Vu24G8AQ2f8ziAV8vihqaW6E6GjE8iNB8rCFNBM=";
  };

  cargoHash = "sha256-GRbauD8kEi9qCjN7gdSidwUmhY6ffJBs3lTI5IOJZ84=";

  doCheck = true;

  meta = {
    description = "Two-way sync between Navidrome and ListenBrainz/CritiqueBrainz";
    homepage = "https://github.com/egecelikci/navidrome-listenbrainz-plugin";
    license = lib.licenses.gpl3;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
