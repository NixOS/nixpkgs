{
  lib,
  fetchzip,
  buildGo127Module,
  nixosTests,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "traefik";
  version = "3.8.3";

  # Archive with static assets for webui
  src = fetchzip {
    url = "https://github.com/traefik/traefik/releases/download/v${finalAttrs.version}/traefik-v${finalAttrs.version}.src.tar.gz";
    hash = "sha256-QAjKdU+LNhvLKbUeUFWE2NwjyXTNnqUkmlGyz93itJk=";
    stripRoot = false;
  };

  vendorHash = "sha256-H62z7vDsK1rjZZvWZ0veXfQh+JJlzLM2FEXRxdX329g=";

  proxyVendor = true;

  subPackages = [ "cmd/traefik" ];

  env.CGO_ENABLED = 0;

  preBuild = ''
    GOOS= GOARCH= go generate

    CODENAME=$(grep -Po "CODENAME \?=\s\K.+$" Makefile)

    ldflags=("-s")
    ldflags+=("-w")
    ldflags+=("-X github.com/traefik/traefik/v${lib.versions.major finalAttrs.version}/pkg/version.Version=${finalAttrs.version}")
    ldflags+=("-X github.com/traefik/traefik/v${lib.versions.major finalAttrs.version}/pkg/version.Codename=$CODENAME")
  '';

  passthru.tests = {
    inherit (nixosTests) traefik;
  };

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    homepage = "https://traefik.io";
    description = "Modern reverse proxy";
    changelog = "https://github.com/traefik/traefik/raw/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      adamcstephens
      djds
      vdemeester
    ];
    mainProgram = "traefik";
  };
})
