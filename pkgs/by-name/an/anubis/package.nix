{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  fetchNpmDeps,
  nixosTests,
  stdenv,
  rustPlatform,
  npmHooks,
  nodejs,
  esbuild,
  brotli,
  zstd,
  cargo,
  bashInteractive,
  llvmPackages,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "anubis";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.28.2";
=======
<<<<<<< HEAD
  version = "1.28.2";
=======
  version = "1.29.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.29.0";
=======
  version = "1.28.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "TecharoHQ";
    repo = "anubis";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-gDbAbOsOPEaMhYFUnMmfKn1ZbiCzVfcUxTJhwd4le6k=";
  };

  vendorHash = "sha256-Jr+VUUU7FF0IksS8xPYzLgpFSj4BW0TVYEFiY5Fr1WI=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-3a9KoaYOHsZvj+j5AsHt81g+3oz2UabJnyCzHWdHgNc=";
  };

  vendorHash = "sha256-6zQRU3/xIRVzMGBeisQ035NzVPWQBFK+jW09t6KOfTY=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-gDbAbOsOPEaMhYFUnMmfKn1ZbiCzVfcUxTJhwd4le6k=";
  };

  vendorHash = "sha256-Jr+VUUU7FF0IksS8xPYzLgpFSj4BW0TVYEFiY5Fr1WI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  npmDeps = fetchNpmDeps {
    name = "anubis-npm-deps";
    inherit (finalAttrs) src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3PV9tbqbOJCCOUa5YC74Dv418ViUvigAKPa6NkBhKZc=";
=======
<<<<<<< HEAD
    hash = "sha256-3PV9tbqbOJCCOUa5YC74Dv418ViUvigAKPa6NkBhKZc=";
=======
    hash = "sha256-N0R2wLcAiWKDiShS6yeRG2F/TrgPROnq4CxarwqFDWM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-N0R2wLcAiWKDiShS6yeRG2F/TrgPROnq4CxarwqFDWM=";
=======
    hash = "sha256-3PV9tbqbOJCCOUa5YC74Dv418ViUvigAKPa6NkBhKZc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-T0lZQyAJLFKrR2kQ2i/WHN15APlEwQ3jBP1w/GUYmuA=";
=======
<<<<<<< HEAD
    hash = "sha256-T0lZQyAJLFKrR2kQ2i/WHN15APlEwQ3jBP1w/GUYmuA=";
=======
    hash = "sha256-UkIOcsGIZgvBc9Idt3C+ysKXNBQztlNo9vEao6EvJGY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-UkIOcsGIZgvBc9Idt3C+ysKXNBQztlNo9vEao6EvJGY=";
=======
    hash = "sha256-T0lZQyAJLFKrR2kQ2i/WHN15APlEwQ3jBP1w/GUYmuA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    esbuild
    brotli
    zstd

    nodejs
    npmHooks.npmConfigHook

    rustPlatform.cargoSetupHook
    cargo
    bashInteractive
    llvmPackages.lld
  ];

  subPackages = [ "cmd/anubis" ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/TecharoHQ/anubis.Version=v${finalAttrs.version}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ "-extldflags=-static" ];

  overrideModAttrs = oa: {
    nativeBuildInputs = lib.subtractLists [
      npmHooks.npmConfigHook
      rustPlatform.cargoSetupHook
    ] oa.nativeBuildInputs;
  };

  postPatch = ''
    patchShebangs \
      ./wasm/scripts/build_*.sh \
      ./web/build.sh \
      ./lib/challenge/*/build.sh
  '';

  preBuild = ''
    # do not run when creating go vendor archive
    if [[ ! $name =~ go-modules ]]; then
      # https://github.com/TecharoHQ/anubis/blob/main/xess/build.sh
      npx postcss ./xess/xess.css -o xess/xess.min.css
      go generate ./...
      ./wasm/scripts/build_wasm.sh
      ./wasm/scripts/build_wasm2js.sh
      ./web/build.sh
    fi
  '';

  preCheck = ''
    export DONT_USE_NETWORK=1
  '';

  __darwinAllowLocalNetworking = true;

  passthru = {
    tests = { inherit (nixosTests) anubis; };
    updateScript = nix-update-script { extraArgs = [ "--version-regex=^v(\\d+\\.\\d+\\.\\d+)$" ]; };
  };

  meta = {
    description = "Weighs the soul of incoming HTTP requests using proof-of-work to stop AI crawlers";
    homepage = "https://anubis.techaro.lol/";
    downloadPage = "https://github.com/TecharoHQ/anubis";
    changelog = "https://github.com/TecharoHQ/anubis/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      knightpp
      soopyc
      ryand56
    ];
    mainProgram = "anubis";
  };
})
