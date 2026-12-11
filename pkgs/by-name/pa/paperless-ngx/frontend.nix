{
  stdenv,
  lib,
  fetchPnpmDeps,
  pnpmConfigHook,
<<<<<<< HEAD
<<<<<<< HEAD
  pnpm_10,
=======
<<<<<<< HEAD
  pnpm_10,
=======
  pnpm_11,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pnpm_11,
=======
  pnpm_10,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nodejs,
  node-gyp,
  pkg-config,
  pango,
  giflib,
  xcbuild,
  src,
  version,
  meta,
  buildPackages,
}:
let
<<<<<<< HEAD
<<<<<<< HEAD
  pnpm = pnpm_10;
=======
<<<<<<< HEAD
  pnpm = pnpm_10;
=======
  pnpm = pnpm_11;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pnpm = pnpm_11;
=======
  pnpm = pnpm_10;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
in
stdenv.mkDerivation (finalAttrs: {
  pname = "paperless-ngx-frontend";
  inherit version;

  src = src + "/src-ui";

  pnpmDeps = fetchPnpmDeps {
    inherit pnpm;
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    fetcherVersion = 4;
    hash = "sha256-E+LGBtLTJ8LllIalNtZta7dSWhqBTIU1Pm/jLQpfSJw=";
=======
<<<<<<< HEAD
    fetcherVersion = 4;
    hash = "sha256-E+LGBtLTJ8LllIalNtZta7dSWhqBTIU1Pm/jLQpfSJw=";
=======
    fetcherVersion = 5;
    hash = "sha256-pzFa1D2IUXZX+wDUld1Y/59uTIJEVKcdN32Ew/QSZQ0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    fetcherVersion = 5;
    hash = "sha256-pzFa1D2IUXZX+wDUld1Y/59uTIJEVKcdN32Ew/QSZQ0=";
=======
    fetcherVersion = 4;
    hash = "sha256-E+LGBtLTJ8LllIalNtZta7dSWhqBTIU1Pm/jLQpfSJw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    node-gyp
    nodejs
    pkg-config
    pnpmConfigHook
    pnpm
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
  ];

  buildInputs = [
    pango
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    giflib
  ];

  CYPRESS_INSTALL_BINARY = "0";
  NG_CLI_ANALYTICS = "false";

  buildPhase = ''
    runHook preBuild

    substituteInPlace node_modules/.pnpm/sass-embedded@*/node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe buildPackages.dart-sass}"];'

    # cat forcefully disables angular cli's spinner which doesn't work with nix' tty which is 0x0
    pnpm run build --configuration production | cat

    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    pnpm run test | cat

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/paperless-ui
    mv ../src/documents/static/frontend $out/lib/paperless-ui/

    runHook postInstall
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  inherit meta;
=======
<<<<<<< HEAD
<<<<<<< HEAD
  inherit meta;
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    inherit (meta)
      description
      homepage
      changelog
      license
      platforms
      maintainers
      ;
  };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  inherit meta;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
})
