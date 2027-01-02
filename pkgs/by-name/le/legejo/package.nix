{
  lib,
  rustPlatform,
  fetchFromGitHub,
  sqlite,
  kepubify,
  makeBinaryWrapper,
  callPackage,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "legejo";
  version = "1.51.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jularboolean";
    repo = "legejo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ym8AqiIxVgPcYb+yHKy45UmKUjNNg0F5uVKYiiP4yi4=";
  };

  sourceRoot = "${finalAttrs.src.name}/server";

  cargoHash = "sha256-ZFFhTeOSy+lczL1jfG+3wpiTMdHyvffgdT3uVGFgfoI=";

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  buildInputs = [
    sqlite
  ];

  nativeCheckInputs = [
    kepubify # needed for kobo::tests::kepubify_does_not_inherit_the_servers_secrets
  ];

  postInstall = ''
    wrapProgram $out/bin/legejo \
      --set LEGEJO_WEB_DIR ${finalAttrs.passthru.legejo-web}
  '';

  passthru = {
    legejo-web = callPackage ./legejo-web.nix { legejo = finalAttrs.finalPackage; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "legejo-web"
      ];
    };
  };

  meta = {
    description = "A self-hosted e-book library with OPDS, Kobo sync, KOReader sync and ActivityPub federation";
    homepage = "https://legejo.se";
    changelog = "https://github.com/jularboolean/legejo/releases/tag/v${finalAttrs.version}";
    mainProgram = "legejo";
    maintainers = [ lib.maintainers.quantenzitrone ];
    license = lib.licenses.agpl3Only;
  };
})
