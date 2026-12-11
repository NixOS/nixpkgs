{
  stdenv,
  makeBinaryWrapper,
  removeReferencesTo,
  srcOnly,
  python3,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  fetchFromGitHub,
  nodejs_24,
  vips,
  pkg-config,
  nixosTests,
  lib,
  nix-update-script,
  cctools,
}:

let
  # upstream bluesky-social/pds uses nodejs 22+ (aims for LTS)
  nodejs = nodejs_24;
  nodeSources = srcOnly nodejs;
  pythonEnv = python3.withPackages (p: [ p.setuptools ]);
  pnpm = pnpm_10;
in

stdenv.mkDerivation (finalAttrs: {
  pname = "pds";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.4.600";
=======
<<<<<<< HEAD
  version = "0.4.600";
=======
  version = "0.4.5069";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.4.5069";
=======
  version = "0.4.600";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "bluesky-social";
    repo = "pds";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-scSKGKUJ3KyQTtQDZoeouwXb+2k3ez0ixv6V0lTnIE8=";
=======
<<<<<<< HEAD
    hash = "sha256-scSKGKUJ3KyQTtQDZoeouwXb+2k3ez0ixv6V0lTnIE8=";
=======
    hash = "sha256-pAs9/wZMk/VxRUsSGpA6sgaHXW3UiW3/l06NdegejTs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-pAs9/wZMk/VxRUsSGpA6sgaHXW3UiW3/l06NdegejTs=";
=======
    hash = "sha256-scSKGKUJ3KyQTtQDZoeouwXb+2k3ez0ixv6V0lTnIE8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/service";

  nativeBuildInputs = [
    makeBinaryWrapper
    nodejs
    pythonEnv
    pkg-config
    pnpmConfigHook
    pnpm
    removeReferencesTo
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools.libtool
  ];

  # Required for `sharp` npm dependency
  buildInputs = [ vips ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;
    inherit pnpm;
    fetcherVersion = 4;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-rIy6sydaXbewdQcscn11EvsXQOemPJIKIVLLEIwiYc4=";
=======
<<<<<<< HEAD
    hash = "sha256-rIy6sydaXbewdQcscn11EvsXQOemPJIKIVLLEIwiYc4=";
=======
    hash = "sha256-uN38EsmbVnGLqTM18UFXqlaYyrZTq5PPCljSSse1W7E=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-uN38EsmbVnGLqTM18UFXqlaYyrZTq5PPCljSSse1W7E=";
=======
    hash = "sha256-rIy6sydaXbewdQcscn11EvsXQOemPJIKIVLLEIwiYc4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  buildPhase = ''
    runHook preBuild

    pushd ./node_modules/.pnpm/better-sqlite3@*/node_modules/better-sqlite3
    npm run build-release --offline --nodedir="${nodeSources}"
    find build -type f -exec remove-references-to -t "${nodeSources}" {} \;
    popd

    makeWrapper "${lib.getExe nodejs}" "$out/bin/pds" \
      --add-flags --enable-source-maps \
      --add-flags "$out/lib/pds/index.ts" \
      --set-default NODE_ENV production

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib/pds}
    mv node_modules $out/lib/pds
    mv index.ts $out/lib/pds

    runHook postInstall
  '';

  passthru = {
    tests = lib.optionalAttrs stdenv.hostPlatform.isLinux { inherit (nixosTests) bluesky-pds; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Bluesky Personal Data Server (PDS)";
    homepage = "https://github.com/bluesky-social/pds";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [
      t4ccer
      isabelroses
    ];
    platforms = lib.platforms.unix;
    mainProgram = "pds";
  };
})
