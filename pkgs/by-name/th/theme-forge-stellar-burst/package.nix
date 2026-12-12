{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_22,
  python3,
  runCommand,
  versionCheckHook,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "theme-forge-stellar-burst";
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "theme-forge-stellar-burst";
    tag = "v${finalAttrs.version}";
    hash = "sha256-l5lT501asA6HxKhSXX1fvMVwp/bYTHaZnAgazqbaUA0=";
  };

  npmDepsHash = "sha256-hMkb6xTygkpk3rDUAsjs8/HzpRBKTGYyHnQQbGEVuWc=";

  nodejs = nodejs_22;

  npmFlags = [ "--ignore-scripts" ];

  # The repository ships prebuilt copies of the directory-snapshot addon;
  # remove them and compile the addon from its C source instead.
  postPatch = ''
    rm -r native/directory-snapshot/prebuilds
  '';

  postBuild = ''
    artifact=$(node --input-type=module -e '
      const { hostArtifact } = await import("./tools/build-directory-snapshot-native.mjs");
      console.log(hostArtifact() ?? "");
    ')
    if [ -z "$artifact" ]; then
      echo "no directory-snapshot artifact for this platform" >&2
      exit 1
    fi
    node tools/build-directory-snapshot-native.mjs \
      --source-build \
      --artifact "$artifact" \
      --compiler "$(type -P "$CC")" \
      --node-include "${nodejs_22}/include/node" \
      --output "$PWD/native/directory-snapshot/prebuilds/$artifact"
  '';

  # The addon's manifest.json records its SHA-256; keep the installed bytes intact.
  dontStrip = true;
  dontPatchELF = true;

  makeWrapperArgs = [
    "--unset"
    "NODE_PATH"
    "--unset"
    "NODE_OPTIONS"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke = runCommand "${finalAttrs.pname}-smoke-test" { } ''
      export HOME="$TMPDIR"
      ${lib.getExe python3} ${./smoke-test.py} ${finalAttrs.finalPackage} ${finalAttrs.version} ${lib.getExe nodejs_22}
      touch "$out"
    '';
  };

  meta = {
    description = "Declarative SVG compiler, transactional installer, and drift checker";
    homepage = "https://github.com/Knowledge-Forge-AI/theme-forge-stellar-burst";
    changelog = "https://github.com/Knowledge-Forge-AI/theme-forge-stellar-burst/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "tfsb";
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
