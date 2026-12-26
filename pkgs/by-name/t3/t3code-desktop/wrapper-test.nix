{
  desktop,
  lib,
  runCommand,
}:

runCommand "t3code-desktop-wrapper" { } ''
  # Check the launcher's environment before Electron starts the app.
  cat > check.cjs <<'JS'
  const assert = require("node:assert/strict");
  assert.equal(process.env.T3CODE_BROWSER_PATH, "${lib.getExe desktop.browser}");
  assert.equal(process.env.T3CODE_DESKTOP_LAUNCHER_PATH, "${lib.getExe desktop}");
  require("node:fs").writeFileSync(process.env.out, "");
  process.exit(0);
  JS
  ELECTRON_RUN_AS_NODE=1 NODE_OPTIONS="--require=$PWD/check.cjs" ${lib.getExe desktop}
''
