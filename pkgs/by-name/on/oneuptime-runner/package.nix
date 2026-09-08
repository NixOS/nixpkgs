{
  lib,
  bash,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  git,
  kubectl,
  makeWrapper,
  nodejs_26,
}:

buildNpmPackage (finalAttrs: {
  pname = "oneuptime-runner";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/Runner";

  nodejs = nodejs_26;

  npmDepsHash = "sha256-K/aOwqISZlroQaSwzFNXGuUYUUyfQqmZ/3Cb8gFfdJo=";

  nativeBuildInputs = [ makeWrapper ];

  # unpackPhase only makes sourceRoot writable, and Common sits outside it.
  postPatch = ''
    chmod -R u+w ..

    substituteInPlace Utils/JavaScriptSandbox/SandboxNetwork.ts Utils/JavaScriptSandbox/SandboxProcess.ts \
      --replace-fail /usr/lib/oneuptime-runner $out/lib/oneuptime-runner
    # The setuid launcher comes from security.wrappers.
    substituteInPlace Utils/JavaScriptSandbox/SandboxIdentity.ts \
      --replace-fail /usr/lib/oneuptime-runner/javascript-sandbox /run/wrappers/bin/oneuptime-runner-javascript-sandbox
    # Move sandbox uids out of systemd's DynamicUser range (61184-65519).
    substituteInPlace Utils/JavaScriptSandbox/{SandboxIdentity.ts,Native/javascript-sandbox.c} \
      --replace-fail 61000 70000 \
      --replace-fail 64999 73999
  '';

  # Runner depends on Common as `file:../Common`, so npm symlinks it rather than installing it.
  preBuild = ''
    (
      cd ../Common
      export npmDeps=${
        fetchNpmDeps {
          name = "oneuptime-common-npm-deps-${finalAttrs.version}";
          src = "${finalAttrs.src}/packages/Common";
          hash = "sha256-/2s0V0M3FrIkxNQJMieJOYcbwjT3BGde8AZNKmQJXlk=";
        }
      }
      npmConfigHook
    )
  '';

  buildPhase = ''
    runHook preBuild

    mkdir build
    for helper in javascript-sandbox javascript-sandbox-no-network; do
      $CC -O2 -o build/$helper Utils/JavaScriptSandbox/Native/$helper.c
    done
    ../Common/node_modules/.bin/esbuild Utils/JavaScriptSandbox/SandboxWorker.ts \
      --bundle --platform=node --external:isolated-vm --outfile=build/javascript-sandbox-worker.js

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -d $out/lib/oneuptime
    mv build $out/lib/oneuptime-runner
    cp -a ../Common $out/lib/oneuptime/Common
    cp -a . $out/lib/oneuptime/Runner

    makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-runner \
      --chdir $out/lib/oneuptime/Runner \
      --add-flags "--no-node-snapshot --require ts-node/register $out/lib/oneuptime/Runner/Index.ts" \
      --set TS_NODE_TRANSPILE_ONLY 1 \
      --set APP_VERSION ${finalAttrs.version} \
      --prefix PATH : ${
        # Runbook steps run under bash, it also supports code fixes which run under git and AI cluster access which runs under kubectl
        lib.makeBinPath [
          bash
          git
          kubectl
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "Self-hosted agent that runs OneUptime runbook steps and AI code fixes inside your own infrastructure";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime-runner";
    # Only arches the seccomp filter and isolated-vm prebuilds support.
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
