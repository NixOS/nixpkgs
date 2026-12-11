{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "webpack-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "7.3.1";
=======
<<<<<<< HEAD
  version = "7.3.1";
=======
  version = "7.3.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "7.3.3";
=======
  version = "7.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "webpack";
    repo = "webpack-cli";
    tag = "webpack-cli@${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-WAfjDPGgoLkwth7UzQpOw44RGf524BysV4i62OiVM28=";
=======
<<<<<<< HEAD
    hash = "sha256-WAfjDPGgoLkwth7UzQpOw44RGf524BysV4i62OiVM28=";
=======
    hash = "sha256-uSr1XGu7WTk32LYYMDnUnPIJwjUJ3xnXVe/amZFmX6w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-uSr1XGu7WTk32LYYMDnUnPIJwjUJ3xnXVe/amZFmX6w=";
=======
    hash = "sha256-WAfjDPGgoLkwth7UzQpOw44RGf524BysV4i62OiVM28=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  npmWorkspace = "packages/webpack-cli";

  npmDepsFetcherVersion = 2;
<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-UbsO5I4cHFMJ7PX7V2X/r5N0rpPwm+QPCEVhxO/UZHg=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-UbsO5I4cHFMJ7PX7V2X/r5N0rpPwm+QPCEVhxO/UZHg=";
=======
  npmDepsHash = "sha256-9NZI+3L2y3RDk/pdhwl/X+GX9ycIt4SLtck6UInCzqU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-9NZI+3L2y3RDk/pdhwl/X+GX9ycIt4SLtck6UInCzqU=";
=======
  npmDepsHash = "sha256-UbsO5I4cHFMJ7PX7V2X/r5N0rpPwm+QPCEVhxO/UZHg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  npmFlags = [ "--legacy-peer-deps" ];

  # `npmBuildHook` runs the workspace's build script but we don't want that here since it doesn't have that
  dontNpmBuild = true;
  buildPhase = ''
    runHook preBuild
    npm run build
    runHook postBuild
  '';

  postFixup = ''
    ln -s $out/bin/webpack-cli $out/bin/webpack
  '';

  # fix `noBrokenSymlinks` errors
  postInstall = ''
    cp -r ./packages $out/lib/node_modules/webpack-cli-monorepo/packages
    pushd $out/lib/node_modules/webpack-cli-monorepo
    rm -rf node_modules/.bin
    ls -la
    popd
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "webpack-cli@(.*)"
    ];
  };

  meta = {
    changelog = "https://github.com/webpack/webpack-cli/blob/webpack-cli%40${finalAttrs.version}/CHANGELOG.md";
    description = "Webpack's Command Line Interface";
    homepage = "https://webpack.js.org/api/cli/";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "webpack";
  };
})
