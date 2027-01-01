{
  curl,
  deepseek-harness,
  nodejs_24,
  runCommand,
  testers,
}:

let
  # Resolve the same workspace modules as the installed CLI.
  nodeTest =
    name: script:
    runCommand "deepseek-harness-${name}" { nativeBuildInputs = [ nodejs_24 ]; } ''
      export HOME=$TMPDIR
      cd ${deepseek-harness}/libexec/dsh
      node --expose-internals --input-type=module <<'JS'
      import assert from 'node:assert/strict'
      import { join } from 'node:path'
      const home = process.env.HOME
      ${script}
      JS
      touch "$out"
    '';
in
{
  version = testers.testVersion { package = deepseek-harness; };

  headless = runCommand "deepseek-harness-headless" { nativeBuildInputs = [ deepseek-harness ]; } ''
    export HOME=$TMPDIR
    dsh headless --help > help.txt
    grep -q 'Usage: dsh --profile headless' help.txt
    touch "$out"
  '';

  workspace = nodeTest "workspace" ''
    import { mkdirSync, writeFileSync } from 'node:fs'
    import { defaultWorkspaceDirectory } from './packages/api/workspace-controller/src/default-directory.ts'

    const config = join(home, 'config')
    process.env.XDG_CONFIG_HOME = config
    mkdirSync(config)
    const dirs = join(config, 'user-dirs.dirs')
    const resolve = () => defaultWorkspaceDirectory(undefined, AbortSignal.timeout(5000))
    const workspace = dir => join(home, dir, 'deepseek-harness', 'default-workspace')

    assert.equal(await resolve(), workspace('Documents'))
    writeFileSync(dirs, 'XDG_DESKTOP_DIR="$HOME/Desktop"\n# XDG_DOCUMENTS_DIR="$HOME/"\n')
    assert.equal(await resolve(), workspace('Documents'))
    writeFileSync(dirs, 'XDG_DOCUMENTS_DIR="$HOME/My Docs"\n')
    assert.equal(await resolve(), workspace('My Docs'))
    writeFileSync(dirs, 'XDG_DOCUMENTS_DIR="$HOME/"\n')
    await assert.rejects(resolve(), /system Documents directory is unavailable/)
  '';

  hmr = nodeTest "hmr" ''
    import { mkdirSync, writeFileSync } from 'node:fs'
    import { createRequire } from 'node:module'
    import { PackageManifests } from './packages/boot/hmr/src/package-manifest.ts'

    const manifests = new PackageManifests()
    const require = createRequire(join(home, 'app.js'))
    const dir = join(home, 'node_modules', 'example')
    mkdirSync(dir, { recursive: true })
    const manifest = join(dir, 'package.json')
    writeFileSync(join(dir, 'a.cjs'), 'module.exports = 1')
    writeFileSync(join(dir, 'b.cjs'), 'module.exports = 2')
    writeFileSync(manifest, '{"exports":"./a.cjs"}')
    assert.equal(require.resolve('example'), join(dir, 'a.cjs'))
    writeFileSync(manifest, '{"exports":"./b.cjs"}')
    assert.equal(require.resolve('example'), join(dir, 'a.cjs'))
    manifests.invalidate(manifest)
    assert.equal(require.resolve('example'), join(dir, 'b.cjs'))
    manifests.dispose()
  '';

  native = nodeTest "native" ''
    import { execFileSync, spawnSync } from 'node:child_process'
    import { open } from 'node:fs/promises'
    import { tryLockExclusive } from '@deepseek-ai/node-addon-system/flock'
    import { launcherPath } from '@deepseek-ai/node-addon-system/landlock-run'
    import { resolveRgPath } from '@deepseek-ai/dsh-util-ripgrep'
    import { resolveConfig } from './packages/terminal/terminal-bash/src/config.ts'
    import pty from 'node-pty'

    const lock = await open(join(home, 'lock'), 'w')
    await tryLockExclusive(lock.fd)
    await lock.close()
    execFileSync(await resolveRgPath(), ['--version'])

    const probe = spawnSync(launcherPath(), ['--probe'], { encoding: 'utf8' })
    if (probe.error) throw probe.error
    if (probe.status === 125) {
      // Builders can run kernels without Landlock.
      assert.match(probe.stderr, /landlock is not enforced by this kernel/)
    } else {
      assert.equal(probe.status, 0, probe.stderr)
      assert.match(probe.stdout, /^landlock: (fully|partially) enforced/)
    }

    const { shellPath } = resolveConfig({})
    const terminal = pty.spawn(shellPath, ['--noprofile', '--norc', '-c', 'exit 42'])
    const { exitCode } = await new Promise(resolve => terminal.onExit(resolve))
    assert.equal(exitCode, 42)
  '';

  web-boot =
    runCommand "deepseek-harness-web-boot"
      {
        nativeBuildInputs = [
          curl
          deepseek-harness
        ];
      }
      ''
        export HOME=$TMPDIR
        dsh --profile web --no-open --port 0 >server.log 2>&1 &
        pid=$!
        trap 'kill "$pid" 2>/dev/null || true' EXIT
        for i in $(seq 1 30); do
          if launch_url=$(grep -om1 'http://127.0.0.1:[0-9]\+/?token=[^[:space:]]*' server.log); then
            break
          fi
          kill -0 "$pid" 2>/dev/null || break
          sleep 1
        done
        if [ -z "''${launch_url:-}" ] || grep -q 'did not activate' server.log; then
          echo "dsh web profile failed to start cleanly" >&2
          sed -E 's/token=[^[:space:]]+/token=<redacted>/g' server.log >&2
          exit 1
        fi
        curl --fail --silent --show-error --location -c cookies.txt "$launch_url" > index.html
        grep -q '<!doctype html>' index.html
        grep -q '<title>DeepSeek Harness</title>' index.html
        touch "$out"
      '';
}
