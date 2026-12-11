{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  nodejs,
  dart-sass,
  nix-update-script,
  nixosTests,
}:

stdenvNoCC.mkDerivation rec {
  pname = "homer";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.11.4";
=======
<<<<<<< HEAD
  version = "26.11.4";
=======
  version = "26.12.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.12.1";
=======
  version = "26.11.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "bastienwirtz";
    repo = "homer";
    rev = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-1Gxu+ZyLwS4dhoZ5AiBDP5HT0HOOp4ZjD+mjwwsz3XQ=";
=======
<<<<<<< HEAD
    hash = "sha256-1Gxu+ZyLwS4dhoZ5AiBDP5HT0HOOp4ZjD+mjwwsz3XQ=";
=======
    hash = "sha256-lbiZEpodsRvTVK+vlg9QGx1w+gxIRZZe4/3MZEm8MLI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lbiZEpodsRvTVK+vlg9QGx1w+gxIRZZe4/3MZEm8MLI=";
=======
    hash = "sha256-1Gxu+ZyLwS4dhoZ5AiBDP5HT0HOOp4ZjD+mjwwsz3XQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmDeps = fetchPnpmDeps {
    inherit
      pname
      version
      src
      ;
    pnpm = pnpm_10;
    fetcherVersion = 3;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-bDGbKKqp6TGFwh2qbBYOnfI8+MwiRheipYBJyrupDKc=";
=======
<<<<<<< HEAD
    hash = "sha256-bDGbKKqp6TGFwh2qbBYOnfI8+MwiRheipYBJyrupDKc=";
=======
    hash = "sha256-rojjg4UeZoncEsIQ14pndZBk9nYki8LPkhLyhiGRUD0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-rojjg4UeZoncEsIQ14pndZBk9nYki8LPkhLyhiGRUD0=";
=======
    hash = "sha256-bDGbKKqp6TGFwh2qbBYOnfI8+MwiRheipYBJyrupDKc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    dart-sass
    pnpmConfigHook
    pnpm_10
  ];

  buildPhase = ''
    runHook preBuild

    # force the sass npm dependency to use our own sass binary instead of the bundled one
    substituteInPlace node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'
    pnpm build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R dist/* $out/

    # Remove sample/demo files from output
    rm -f $out/assets/*.yml.dist
    rm -f $out/assets/*.css.sample

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests.homer) caddy nginx;
    };
  };

  meta = {
    description = "Very simple static homepage for your server";
    homepage = "https://github.com/bastienwirtz/homer";
    changelog = "https://github.com/bastienwirtz/homer/releases";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      stunkymonkey
      christoph-heiss
    ];
    platforms = lib.platforms.all;
  };
}
