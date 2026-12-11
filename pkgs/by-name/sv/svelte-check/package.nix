{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpmBuildHook,
  pnpm_10,
  nodejs,
  makeBinaryWrapper,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "svelte-check";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.7.8";
=======
<<<<<<< HEAD
  version = "4.7.8";
=======
  version = "4.8.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.8.1";
=======
  version = "4.7.8";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "sveltejs";
    repo = "language-tools";
    tag = "svelte-check@${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-UjNOWCKSFIyO4wAxlhY8wsnc3uxpnxDvQpEzjgT/M+A=";
=======
<<<<<<< HEAD
    hash = "sha256-UjNOWCKSFIyO4wAxlhY8wsnc3uxpnxDvQpEzjgT/M+A=";
=======
    hash = "sha256-fVeRmIRGShYiMtbu+L0N7EpQrG4NQa6Fw+ywnBu4kkI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-fVeRmIRGShYiMtbu+L0N7EpQrG4NQa6Fw+ywnBu4kkI=";
=======
    hash = "sha256-UjNOWCKSFIyO4wAxlhY8wsnc3uxpnxDvQpEzjgT/M+A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmWorkspaces = [ "svelte-check..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 3;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-9mdeJk8HDpR+l4pX4l/M1ENz36KKkLNTTk1z/9tjqGA=";
=======
<<<<<<< HEAD
    hash = "sha256-9mdeJk8HDpR+l4pX4l/M1ENz36KKkLNTTk1z/9tjqGA=";
=======
    hash = "sha256-TKcT4r1i+9s1ZY9WlON89kg7H776jD72PA4+a0Nqp68=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-TKcT4r1i+9s1ZY9WlON89kg7H776jD72PA4+a0Nqp68=";
=======
    hash = "sha256-9mdeJk8HDpR+l4pX4l/M1ENz36KKkLNTTk1z/9tjqGA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpmBuildHook
    pnpm
    makeBinaryWrapper
  ];

  installPhase = ''
        runHook preInstall

    cp -rL packages/svelte-check/node_modules/svelte "$TMPDIR/svelte"
        rm -rf node_modules packages/*/node_modules
        pnpm install --filter=svelte-check... --prod --frozen-lockfile --offline --force --ignore-scripts
        cp -r "$TMPDIR/svelte" packages/svelte-check/node_modules/svelte

        mkdir -p $out/lib/node_modules/svelte-check/
        mkdir -p $out/bin

        mv {packages,node_modules} $out/lib/node_modules/svelte-check/

        makeWrapper ${lib.getExe nodejs} $out/bin/svelte-check \
          --add-flags "$out/lib/node_modules/svelte-check/packages/svelte-check/bin/svelte-check" \
          --set NODE_PATH "$out/lib/node_modules/svelte-check/packages/svelte-check/node_modules/"

        runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "svelte-check@(.*)"
    ];
  };

  meta = {
    description = "Svelte code checker";
    downloadPage = "https://www.npmjs.com/package/svelte-check";
    homepage = "https://github.com/sveltejs/language-tools";
    license = lib.licenses.mit;
    mainProgram = "svelte-check";
    maintainers = with lib.maintainers; [ dfjay ];
  };
})
