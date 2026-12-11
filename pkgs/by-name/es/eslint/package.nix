{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  # webpack,
}:
buildNpmPackage (finalAttrs: {
  pname = "eslint";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "10.16.0";
=======
<<<<<<< HEAD
  version = "10.16.0";
=======
  version = "10.17.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "10.17.0";
=======
  version = "10.16.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "eslint";
    repo = "eslint";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-sv4IO3Nm2TpBbs7eRhnmdS28BEkcmExH9O8utXqqj30=";
=======
<<<<<<< HEAD
    hash = "sha256-sv4IO3Nm2TpBbs7eRhnmdS28BEkcmExH9O8utXqqj30=";
=======
    hash = "sha256-ul8Pf+jPy0X45/1cPBHtXUeM+uz4AKDtapKvtmgvZA8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ul8Pf+jPy0X45/1cPBHtXUeM+uz4AKDtapKvtmgvZA8=";
=======
    hash = "sha256-sv4IO3Nm2TpBbs7eRhnmdS28BEkcmExH9O8utXqqj30=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # NOTE: Generating lock-file
  # npm install --package-lock-only
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-pCJSdq0EGSiJxDb4AmL2XAhz0JLkwcyDmGlaYcwYIqs=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-pCJSdq0EGSiJxDb4AmL2XAhz0JLkwcyDmGlaYcwYIqs=";
=======
  npmDepsHash = "sha256-dShVQH6+qovn11OOFo6ZkdsjRtNWnRToe0pxCfYAmYQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-dShVQH6+qovn11OOFo6ZkdsjRtNWnRToe0pxCfYAmYQ=";
=======
  npmDepsHash = "sha256-pCJSdq0EGSiJxDb4AmL2XAhz0JLkwcyDmGlaYcwYIqs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  npmInstallFlags = [ "--omit=dev" ];

  dontNpmBuild = true;
  dontNpmPrune = true;

  # Delete dangling symlinks
  preFixup = ''
    rm $out/lib/node_modules/eslint/node_modules/{eslint-config-eslint,@eslint/js}
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  meta = {
    changelog = "https://github.com/eslint/eslint/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Find and fix problems in your JavaScript code";
    homepage = "https://eslint.org";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mdaniels5757
      onny
    ];
  };
})
