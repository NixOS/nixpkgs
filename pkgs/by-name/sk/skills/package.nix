{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_10,
  nodejs,
  pnpmConfigHook,
  nix-update-script,
  testers,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "skills";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.10.1";
=======
<<<<<<< HEAD
  version = "1.10.1";
=======
  version = "1.11.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.11.0";
=======
  version = "1.10.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "vercel-labs";
    repo = "skills";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-OE85DVorVd1lBySKZRdpucMp06Y913iPmAyAVjVXe5Y=";
=======
<<<<<<< HEAD
    hash = "sha256-OE85DVorVd1lBySKZRdpucMp06Y913iPmAyAVjVXe5Y=";
=======
    hash = "sha256-47CkmTmZz4y48XY4RCTQylELMxalOEHh9jiK1UDfI70=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-47CkmTmZz4y48XY4RCTQylELMxalOEHh9jiK1UDfI70=";
=======
    hash = "sha256-OE85DVorVd1lBySKZRdpucMp06Y913iPmAyAVjVXe5Y=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmDeps = fetchPnpmDeps {
    fetcherVersion = 3;
    inherit (finalAttrs) pname version src;
    inherit pnpm;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-I8d+gUM6rNIzEXwdXzjGx6/LiZmTxPjJGNtcI9EVYB0=";
=======
<<<<<<< HEAD
    hash = "sha256-I8d+gUM6rNIzEXwdXzjGx6/LiZmTxPjJGNtcI9EVYB0=";
=======
    hash = "sha256-iCg3rsW6SYgbcAF+bu8pHak/gj8HRJkkpQtnntbNHxQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-iCg3rsW6SYgbcAF+bu8pHak/gj8HRJkkpQtnntbNHxQ=";
=======
    hash = "sha256-I8d+gUM6rNIzEXwdXzjGx6/LiZmTxPjJGNtcI9EVYB0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
  ];

  buildInputs = [
    nodejs
  ];

  buildPhase = ''
    runHook preBuild

    node_modules/.bin/obuild

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    rm -rf node_modules
    pnpm install --force --offline --production --ignore-scripts

    mkdir -p $out/lib/node_modules/skills/
    mkdir $out/bin
    cp -r dist bin node_modules package.json $out/lib/node_modules/skills

    ln -s $out/lib/node_modules/skills/bin/cli.mjs $out/bin/skills
    chmod +x $out/bin/skills
    patchShebangs $out/bin/skills

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };
  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
  };

  meta = {
    changelog = "https://github.com/vercel-labs/skills/releases/tag/v${finalAttrs.version}";
    description = "The open agent skills tool";
    homepage = "https://github.com/vercel-labs/skills";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "skills";
  };
})
