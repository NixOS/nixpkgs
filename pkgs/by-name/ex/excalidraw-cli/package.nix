{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  nodejs,
  pnpm_11,
  pnpmBuildHook,
  pnpmConfigHook,
  npmHooks,
  util-linux,
  versionCheckHook,
  writeShellApplication,
  common-updater-scripts,
  curl,
  jq,
  nix-update,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "excalidraw-cli";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "excalidraw";
    repo = "cli";
    rev = "a17ec1f9d1ad16004acd320cf81422f7138a4a36";
    hash = "sha256-KedSpL8bxNcynfjSnWpipD82dLgMyH4Vciw1nEogZoE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace test/oauth.test.ts \
      --replace-fail '#!/usr/bin/env node' '#!${lib.getExe nodejs}'
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-h0BfcuMe+B95EKdHkb2oBRxZ9GzwDQtXWEwp/G1MoTA=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpmBuildHook
    pnpm_11
    npmHooks.npmInstallHook
  ];

  doCheck = true;
  __darwinAllowLocalNetworking = true;
  nativeCheckInputs = [ util-linux ];
  checkPhase = ''
    runHook preCheck

    pnpm test

    runHook postCheck
  '';

  preInstall = ''
    CI=true pnpm prune --prod --ignore-scripts
  '';

  dontNpmPrune = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "${finalAttrs.pname}-update";
    runtimeInputs = [
      common-updater-scripts
      curl
      jq
      nix-update
    ];
    text = ''
      attr="''${UPDATE_NIX_ATTR_PATH:-${finalAttrs.pname}}"
      current_version="''${UPDATE_NIX_OLD_VERSION:-${finalAttrs.version}}"

      meta="$(curl -fsSL https://registry.npmjs.org/@excalidraw/cli/latest)"
      latest_version="$(jq -er .version <<< "$meta")"
      revision="$(jq -er .gitHead <<< "$meta")"

      if [[ "$current_version" == "$latest_version" ]]; then
        exit 0
      fi

      update-source-version "$attr" "$latest_version" "${lib.fakeHash}" --rev="$revision"
      nix-update "$attr" --version=skip
    '';
  });

  meta = {
    description = "Manage Excalidraw workspace resources through the public API and render scenes locally as PNG";
    homepage = "https://github.com/excalidraw/cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ davinci42 ];
    mainProgram = "excalidraw";
    platforms = nodejs.meta.platforms;
  };
})
