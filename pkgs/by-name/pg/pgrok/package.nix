{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nodejs,
  pnpm_11_latest,
  fetchPnpmDeps,
  pnpmConfigHook,
}:

buildGoModule (finalAttrs: {
  pname = "pgrok";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "pgrok";
    repo = "pgrok";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ru/YoyzmenLqs23KXT3aiJMzhvWe9Y/mBNs3Okrum78=";
  };

  outputs = [
    "out"
    "server"
  ];

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm_11_latest
  ];

  postPatch = ''
    # Rename directories to avoid binary naming conflicts (both would be named "cli")
    mv pgrok/cli pgrok/pgrok
    mv pgrokd/cli pgrokd/pgrokd

    # Update references in Go code and web app package.json to match renamed directory
    substituteInPlace pgrokd/pgrokd/main.go \
      --replace-fail "github.com/pgrok/pgrok/pgrokd/cli/internal/web" "github.com/pgrok/pgrok/pgrokd/pgrokd/internal/web"
    substituteInPlace pgrokd/web/package.json \
      --replace-fail "../cli/internal/web/dist" "../pgrokd/internal/web/dist"
  '';

  env.pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    pnpm = pnpm_11_latest;
    fetcherVersion = 4;
    hash = "sha256-8CLAtxqNgcVIUw4RKAy6jKlErmkgZYyVYFdrD+jyfAA=";
  };

  vendorHash = "sha256-aRQJMUAIVqo3KTiG93inQYAdO07SgVUfAQvKXFYQoMU=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X main.commit=unknown"
    "-X main.date=unknown"
  ];

  subPackages = [
    "pgrok/pgrok"
    "pgrokd/pgrokd"
  ];

  preBuild = ''
    pushd pgrokd/web

    pnpm run build

    popd
  '';

  postInstall = ''
    moveToOutput bin/pgrokd $server
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Selfhosted TCP/HTTP tunnel, ngrok alternative, written in Go";
    homepage = "https://github.com/pgrok/pgrok";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tbutter ];
    mainProgram = "pgrok";
  };
})
