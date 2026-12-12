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
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "degoog-org";
    repo = "degoog";
    tag = finalAttrs.version;
    hash = "sha256-bO0JoA5/gw43Y6B1CwZaFo8IJlwyn9yVgTktlDnjpF8=";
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

  npmDepsHash = "sha256-lJbRfRFOL884oMN/87TiKUe3G0rRxlaXBpFNrDhiZTU=";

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
    description = "Search engine aggregator with a comprehensive plugin/extension system";
    homepage = "https://github.com/degoog-org/degoog";
    license = lib.licenses.agpl3Only;
    mainProgram = "degoog";
    maintainers = with lib.maintainers; [
      cybardev
    ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
