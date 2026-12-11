{
  src,
  version,

  stdenv,
  nodejs_24,
  pnpm,
  fetchPnpmDeps,
  pnpmConfigHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "grimmory-frontend";
  inherit version src;

  strictDeps = true;
  __structuredAttrs = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
<<<<<<< HEAD
<<<<<<< HEAD
    fetcherVersion = 4;
    hash = "sha256-a8uiK/tkzPUPHycjVZ6UVAozfBGDz5o2ipYpG3TmR1o=";
=======
<<<<<<< HEAD
    fetcherVersion = 4;
    hash = "sha256-a8uiK/tkzPUPHycjVZ6UVAozfBGDz5o2ipYpG3TmR1o=";
=======
    fetcherVersion = 5;
    hash = "sha256-a/KCdzbYl9IFeu8vmel5uwkIGP+Viz30e6fjM+/lSkA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    fetcherVersion = 5;
    hash = "sha256-a/KCdzbYl9IFeu8vmel5uwkIGP+Viz30e6fjM+/lSkA=";
=======
    fetcherVersion = 4;
    hash = "sha256-a8uiK/tkzPUPHycjVZ6UVAozfBGDz5o2ipYpG3TmR1o=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs_24
    pnpm
    pnpmConfigHook
  ];

  pnpmWorkspaces = [ "grimmory" ];

  env.NG_CLI_ANALYTICS = "false";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  # Use JavaScript Sass instead of the bundled Dart executable.
  env.NG_BUILD_SASS_EMBEDDED = "false";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # Use JavaScript Sass instead of the bundled Dart executable.
  env.NG_BUILD_SASS_EMBEDDED = "false";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  env.CI = "1";

  buildPhase = ''
    runHook preBuild

    pnpm --filter=grimmory run build:prod

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -rv frontend/dist/grimmory/browser/* $out/

    runHook postInstall
  '';
})
