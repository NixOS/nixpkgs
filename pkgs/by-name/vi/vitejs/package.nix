{
  lib,
  stdenv,
  fetchFromGitHub,
  pnpm_12,
  nodejs_24,
  makeWrapper,
  pnpmConfigHook,
  fetchPnpmDeps,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vitejs";
  version = "8.4.1";

  src = fetchFromGitHub {
    owner = "vitejs";
    repo = "vite";
    rev = "v${finalAttrs.version}";
    hash = "sha256-msKMVg3+trO2SuUIlUGuHzqS3S2jUOey1sIaEQQeQ1U=";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs_24
    pnpmConfigHook
    pnpm_12
  ];

  pnpmWorkspaces = [ "vite" ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = "sha256-DSYbfF5BUJH4jNmxH6/+7YtPf8JxZ9fOj9J0Wem+13o=";
  };

  buildPhase = ''
    runHook preBuild

    pnpm --filter=vite build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib/vite}
    cp -r {packages,node_modules} $out/lib/vite

    makeWrapper ${lib.getExe nodejs_24} $out/bin/vite \
      --inherit-argv0 \
      --add-flags $out/lib/vite/packages/vite/bin/vite.js

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "Frontend tooling for NodeJS";
    homepage = "https://github.com/vitejs/vite";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "vite";
  };
})
