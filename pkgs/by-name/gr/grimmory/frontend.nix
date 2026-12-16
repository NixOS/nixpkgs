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
    fetcherVersion = 5;
    hash = "sha256-a/KCdzbYl9IFeu8vmel5uwkIGP+Viz30e6fjM+/lSkA=";
  };

  nativeBuildInputs = [
    nodejs_24
    pnpm
    pnpmConfigHook
  ];

  pnpmWorkspaces = [ "grimmory" ];

  env.NG_CLI_ANALYTICS = "false";
  # Use JavaScript Sass instead of the bundled Dart executable.
  env.NG_BUILD_SASS_EMBEDDED = "false";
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
