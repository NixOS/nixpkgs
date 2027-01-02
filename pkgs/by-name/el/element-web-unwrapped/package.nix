{
  lib,
  stdenv,
  fetchFromGitHub,
  jq,
  nodejs,
  jitsi-meet,
  fetchPnpmDeps,
  pnpm_12,
  pnpmConfigHook,
  faketty,
}:

let
  pnpm = pnpm_12;
  noPhoningHome = {
    disable_guests = true; # disable automatic guest account registration at matrix.org
  };
  # Do not inherit jitsi-meet's knownVulnerabilities (libolm).
  # https://github.com/NixOS/nixpkgs/pull/335753
  # https://github.com/NixOS/nixpkgs/pull/334638
  jitsi-meet-override = jitsi-meet.overrideAttrs (previousAttrs: {
    meta = removeAttrs previousAttrs.meta [ "knownVulnerabilities" ];
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "element-web";
  version = "1.12.38";

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "element-web";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DHb5ThUo1yUPgeiGvjo1Z6jqDzQ0sJtgzr08o473l0M=";
  };

  pnpmDeps = fetchPnpmDeps {
    pname = "element";
    inherit (finalAttrs) version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-b1z7NrRVdyyUsBjPDZevefWqM9E3ftoRogsJCmTMrQE=";
  };

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NX_DAEMON = "false";
  };

  nativeBuildInputs = [
    jq
    nodejs
    pnpm
    pnpmConfigHook
    faketty
  ];

  # pnpmConfigHook only patches shebangs in the root node_modules. Workspace bin
  # shims keep `#!/bin/sh`, i.e. bash 3.2 on Darwin, whose `command -p -v` answers
  # from PATH, so the shims call `command -p sed` and fail in the sandbox.
  preBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    patchShebangs apps/*/node_modules/.bin packages/*/node_modules/.bin
  '';

  # faketty is required to work around a bug in nx.
  # See: https://github.com/nrwl/nx/issues/22445
  buildPhase = ''
    runHook preBuild

    cd apps/web

    export VERSION=${finalAttrs.version}
    faketty pnpm run build --outputStyle=static

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -R webapp $out
    cp ${jitsi-meet-override}/libs/external_api.min.js $out/jitsi_external_api.min.js
    echo "${finalAttrs.version}" > "$out/version"
    jq -s '.[0] * $conf' "config.sample.json" --argjson "conf" '${builtins.toJSON noPhoningHome}' > "$out/config.json"

    runHook postInstall
  '';

  meta = {
    description = "Matrix client for the web";
    homepage = "https://element.io/";
    changelog = "https://github.com/element-hq/element-web/blob/v${finalAttrs.version}/CHANGELOG.md";
    teams = [ lib.teams.matrix ];
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.all;
  };
})
