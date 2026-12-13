{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
  stdenv,
  pkg-config,
  node-gyp,
  python3,
  vips,
}:
buildNpmPackage (finalAttrs: {
  pname = "tformula";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "mikewang817";
    repo = "TFormula";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LBIfARXLsL9HiulKVZmvsqOXE/0xAnbFuz8HxvCltMM=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  npmDepsHash = "sha256-MmMWgOyWDmxKFNk49Ygy29Mh36QR/za9v9kdDWngA+E=";
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    ./node_modules/.bin/vitest run --testNamePattern='^(?!.*(?:survives an editor-style atomic replacement|reloads Markdown after an atomic save without restarting)).*$'
    runHook postCheck
  '';

  nativeBuildInputs = [
    makeWrapper
    node-gyp
    pkg-config
    python3
  ];

  buildInputs = [ vips ];

  env.SHARP_FORCE_GLOBAL_LIBVIPS = "1";
  env.npm_config_node_gyp = "${node-gyp}/lib/node_modules/node-gyp/bin/node-gyp.js";
  env.NODE_PATH = "${node-gyp}/lib/node_modules";
  preBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    chmod +x "node_modules/node-pty/prebuilds/darwin-${
      if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"
    }/spawn-helper"
  '';

  postInstall = ''
    wrapProgram $out/bin/tformula \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]}
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      chmod +x "$out/lib/node_modules/tformula/node_modules/node-pty/prebuilds/darwin-arm64/spawn-helper"
    ''}
    install -Dm644 ./LICENSE $out/share/licenses/tformula/LICENSE
  '';

  meta = {
    description = "Render scientific LaTeX directly inside cli agents and read Markdown in the terminal";
    homepage = "https://github.com/mikewang817/TFormula";
    changelog = "https://github.com/mikewang817/TFormula/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.proitheus ];
    mainProgram = "tformula";
    platforms = lib.platforms.unix;
  };
})
