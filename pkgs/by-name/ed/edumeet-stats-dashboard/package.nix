{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  roboto,
  nix-update-script,
  basePath ? "",
  apiBaseUrl ? "",
}:

buildNpmPackage (finalAttrs: {
  pname = "edumeet-stats-dashboard";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-stats-dashboard";
    rev = "0de41f4e4733e655e4f1ba8f0dc547755d0e3bbd";
    hash = "sha256-yqPdgHoOidFmaFW9Bh0CjpBTOf3oGh/JGkSWSaMnB7o=";
  };

  npmDepsHash = "sha256-4h+3QzkwO8Dfr3PMOxCVZzxuZLAnPP4m5r/9pthNeOw=";

  patches = [
    ./0001-local-roboto-font.patch
    ./0002-package-lock-resolved.patch
  ];

  env = {
    NEXT_TELEMETRY_DISABLED = "1";
    NEXT_PUBLIC_BASE_PATH = basePath;
    NEXT_PUBLIC_API_BASE_URL = apiBaseUrl;
  };

  postPatch = ''
    mkdir -p app/fonts
    cp ${roboto}/share/fonts/truetype/Roboto-{Light,Regular,Medium,Bold}.ttf app/fonts/
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    npm run typecheck
    npm test

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/edumeet-stats-dashboard
    cp -r .next/standalone/. $out/lib/edumeet-stats-dashboard/
    cp -r public $out/lib/edumeet-stats-dashboard/public
    cp -r .next/static $out/lib/edumeet-stats-dashboard/.next/static

    makeWrapper ${lib.getExe nodejs} $out/bin/edumeet-stats-dashboard \
      --add-flags "$out/lib/edumeet-stats-dashboard/server.js" \
      --set NODE_ENV production \
      --set NEXT_TELEMETRY_DISABLED 1

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "WebRTC call quality diagnostics dashboard for eduMEET";
    homepage = "https://github.com/edumeet/edumeet-stats-dashboard";
    license = lib.licenses.asl20;
    mainProgram = "edumeet-stats-dashboard";
    platforms = lib.platforms.linux;
    teams = with lib.teams; [ ngi ];
  };
})
