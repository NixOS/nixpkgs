{
  lib,
  buildNpmPackage,
  dnsutils,
  fetchFromGitHub,
  fetchNpmDeps,
  fping,
  iputils,
  makeWrapper,
  nodejs_26,
  playwright-driver,
  playwright-test,
  runCommand,
  traceroute,
}:

let
  # The probe skips symlinked browser dirs and never tries arm64's chrome-linux-arm64.
  browsers = runCommand "oneuptime-probe-browsers" { } ''
    mkdir -p $out/chromium $out/firefox
    ln -s ${playwright-driver.components.chromium}/chrome-linux* $out/chromium/chrome-linux
    ln -s ${playwright-driver.components.firefox}/firefox $out/firefox/firefox
  '';
in
buildNpmPackage (finalAttrs: {
  pname = "oneuptime-probe";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/Probe";

  nodejs = nodejs_26;

  npmDepsHash = "sha256-NZrFZ/K5FCIICa0ciWcMauyAMKPwLGJ0FlWaJl620KU=";

  # Skip native extras: msnodesqlv8 (needs unixODBC) and ssh2's cpu-features.
  npmFlags = [ "--omit=optional" ];

  nativeBuildInputs = [ makeWrapper ];

  # unpackPhase only makes sourceRoot writable, and Common sits outside it.
  postPatch = ''
    chmod -R u+w ..

    # The ICMP check only looks for ping at FHS paths.
    substituteInPlace Utils/ProbeCapabilityCheck.ts \
      --replace-fail '"/bin/ping",' '"${lib.getExe' iputils "ping"}",'
  '';

  # Probe depends on Common as `file:../Common`, so npm symlinks it rather than
  # installing it. Common still needs the optional dependencies Probe omits.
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
      npmFlags=()
      npmConfigHook
    )
  '';

  dontNpmBuild = true;

  # Use the Playwright release nixpkgs's browsers are built for.
  postBuild = ''
    for pkg in playwright playwright-core; do
      rm -rf node_modules/$pkg
      cp -r --no-preserve=mode ${playwright-test}/lib/node_modules/$pkg node_modules/$pkg
    done
  '';

  installPhase = ''
    runHook preInstall

    install -d $out/lib/oneuptime
    cp -a ../Common $out/lib/oneuptime/Common
    cp -a . $out/lib/oneuptime/Probe

    makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-probe \
      --chdir $out/lib/oneuptime/Probe \
      --add-flags "--no-node-snapshot --require ts-node/register $out/lib/oneuptime/Probe/Index.ts" \
      --set TS_NODE_TRANSPILE_ONLY 1 \
      --set APP_VERSION ${finalAttrs.version} \
      --set PLAYWRIGHT_BROWSERS_PATH ${browsers} \
      --prefix PATH : ${
        # Monitors shell out to these for networking checks
        lib.makeBinPath [
          dnsutils
          fping
          iputils
          traceroute
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "OneUptime monitoring probe";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime-probe";
    platforms = lib.platforms.linux;
  };
})
