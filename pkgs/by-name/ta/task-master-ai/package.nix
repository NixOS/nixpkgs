{
  lib,
  buildNpmPackage,
  fetchurl,
  jq,
  nodejs,
  nix-update-script,
  versionCheckHook,
  stdenv, # for meta.broken
}:
buildNpmPackage (finalAttrs: {
  pname = "task-master-ai";
  version = "0.43.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/task-master-ai/-/task-master-ai-${finalAttrs.version}.tgz";
    hash = "sha256-W3kih+wuYdNCi/i/aA/m3w/s/ndVQ0LAGsD+660lxaU=";
  };

  # nix-update generates the lockfile at postUnpack, before postPatch.
  unpackPhase = ''
    runHook preUnpack
    unpackFile "$src"
    sourceRoot=package
    jq --tab 'del(.workspaces, .devDependencies, .scripts)' package/package.json > package.json
    mv package.json package/package.json
    cp ${./package-lock.json} package/package-lock.json
    runHook postUnpack
  '';

  # fetchNpmDeps runs its own unpack phase.
  postPatch = ''
    cp -f ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-yvFzWnjteHwWRQGGNBVkzcJ8NgMgNdbhw/YdpNvBEJQ=";

  nativeBuildInputs = [ jq ];

  dontNpmBuild = true;

  # https://github.com/eyaltoledano/claude-task-master/issues/1725
  postInstall = ''
    substituteInPlace "$out"/lib/node_modules/task-master-ai/dist/commands-*.js \
      --replace-fail 'let e=await import(`react`),t=await bt();' 'let t=await bt(),e=t&&await import(`react`);'
  '';

  npmFlags = [ "--ignore-scripts" ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ nodejs ])
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  env = {
    PUPPETEER_SKIP_DOWNLOAD = 1;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  installCheckPhase = ''
    runHook preInstallCheck
    HOME="$TMPDIR" "$out/bin/task-master" tui > /dev/null
    runHook postInstallCheck
  '';
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/task-master";

  meta = {
    description = "Node.js agentic AI workflow orchestrator";
    homepage = "https://github.com/eyaltoledano/claude-task-master";
    changelog = "https://github.com/eyaltoledano/claude-task-master/blob/task-master-ai@${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      commons-clause
    ];
    mainProgram = "task-master";
    maintainers = [ lib.maintainers.repparw ];
    platforms = lib.platforms.all;
    # last successful hydra build on darwin was in 2025
    broken = stdenv.hostPlatform.isDarwin;
  };
})
