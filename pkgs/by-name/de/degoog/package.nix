{
  lib,
  bun,
  makeWrapper,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "degoog";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "degoog-org";
    repo = "degoog";
    tag = finalAttrs.version;
    hash = "sha256-ZX1oL2xyok997RL5J8ihY3itsHbZ33kAORKSrOU6Ju4=";
  };

  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    bun
  ];

  # Upstream includes bun.lock only, so we vendor package-lock.json and update it in passthru.updateScript
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-CHD8prLy79RXmZlsgL1rC9w/UXMGpPRREvq+WcHaWdE=";

  postInstall = ''
    # Built client assets are gitignored, so npm pack omits them; copy them in.
    cp -r src/public/. $out/lib/node_modules/degoog/src/public/

    # DEGOOG_DATA_DIR must be set, as it otherwise defaults to inside $out and crashes due to being read-only
    makeWrapper ${lib.getExe bun} $out/bin/degoog \
      --add-flags "run start" \
      --chdir $out/lib/node_modules/degoog \
      --run 'export DEGOOG_DATA_DIR="''${DEGOOG_DATA_DIR:-''${XDG_DATA_HOME:-$HOME/.local/share}/degoog}"; mkdir -p "$DEGOOG_DATA_DIR"' \
      --inherit-argv0
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  meta = {
    description = "Search engine aggregator with a plugin system";
    homepage = "https://github.com/degoog-org/degoog";
    changelog = "https://github.com/degoog-org/degoog/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "degoog";
    maintainers = with lib.maintainers; [
      cybardev
    ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
