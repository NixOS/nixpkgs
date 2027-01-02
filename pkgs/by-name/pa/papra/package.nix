{
  makeBinaryWrapper,
  nodejs_26,
  nodejs-slim_26,
  node-gyp,
  fetchPnpmDeps,
  fetchFromGitHub,
  pnpm_11_latest,
  pnpmConfigHook,
  stdenv,
  lib,
  vips,
  pkg-config,
  python3,
  nix-update-script,
  tsx,
  nixosTests,
}:
let
  pnpm = pnpm_11_latest.override { nodejs-slim = nodejs-slim_26; };
  nodejs = nodejs_26;
  tsx' = tsx.override { nodejs-slim_24 = nodejs-slim_26; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "papra";
  version = "26.7.1";

  src = fetchFromGitHub {
    owner = "papra-hq";
    repo = "papra";
    tag = "@papra/app@${finalAttrs.version}";
    hash = "sha256-LiGEo+aANVJdBnGDuU/2Iir8gSTYHcbCqAHPMnKvg8E=";
  };

  pnpmWorkspaces = [
    "@papra/app-client..."
    "@papra/app-server..."
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    pnpm = pnpm;
    fetcherVersion = 4;
    hash = "sha256-iZIZFRjzeLUSKneyGwX++IUDgIZ079JgNo74RcHh/4E=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    nodejs
    node-gyp
    python3
    pkg-config
    pnpmConfigHook
    pnpm
  ];

  buildInputs = [
    vips
  ];

  env.SHARP_FORCE_GLOBAL_LIBVIPS = 1;
  env.npm_config_nodedir = nodejs;

  postPatch = ''
    substituteInPlace apps/papra-server/src/modules/app/static-assets/static-assets.routes.ts \
      --replace-fail "./public" "$out/lib/public" \
      --replace-fail "public/index.html" "$out/lib/public/index.html"
  '';

  buildPhase = ''
    runHook preBuild

    pnpm --filter "@papra/app-client..." run build
    pnpm --filter "@papra/app-server..." run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib}

    pnpm config set --location=project injectWorkspacePackages true
    pnpm deploy --ignore-script --filter=@papra/app-server --prod $out/lib/

    mkdir -p $out/lib/public
    cp -r apps/papra-client/dist/* $out/lib/public/

    makeWrapper "${lib.getExe nodejs}" $out/bin/papra \
      --add-flags "$out/lib/dist/index.js" \
      --set "NODE_PATH" $out/lib/node_modules

    makeWrapper "${lib.getExe tsx'}" $out/bin/papra-migrate-up \
      --add-flags "$out/lib/src/scripts/migrate-up.script.ts"

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.nixos = nixosTests.papra;
  };

  meta = {
    description = "Open-source document management platform designed to help you organize, secure, and archive your files effortlessly.";
    homepage = "https://papra.app/";
    changelog = "https://github.com/papra-hq/papra/releases";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      wariuccio
      miniharinn
    ];
  };
})
