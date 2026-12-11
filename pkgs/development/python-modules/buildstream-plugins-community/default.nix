{
  lib,
  buildPythonPackage,
  fetchFromGitLab,
  gitUpdater,
  nixosTests,
  setuptools,
  setuptools-scm,
  # Optional plugin dependencies, matching upstream's pyproject.toml extras.
  arpy,
  dulwich,
  packaging,
  requests,
  tomlkit,
}:
buildPythonPackage (finalAttrs: {
  pname = "buildstream-plugins-community";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.5.0";
=======
<<<<<<< HEAD
  version = "2.5.0";
=======
  version = "2.6.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.6.0";
=======
  version = "2.5.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitLab {
    owner = "buildstream";
    repo = "buildstream-plugins-community";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Ti77M9S4QzOBrENl4jRufwiqWLLdbr/w4ZQaJc7JEDA=";
=======
<<<<<<< HEAD
    hash = "sha256-Ti77M9S4QzOBrENl4jRufwiqWLLdbr/w4ZQaJc7JEDA=";
=======
    hash = "sha256-5B85yn4eti6sUtozfPaxK0y0tfF5KOvS2XvMPidrJT4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-5B85yn4eti6sUtozfPaxK0y0tfF5KOvS2XvMPidrJT4=";
=======
    hash = "sha256-Ti77M9S4QzOBrENl4jRufwiqWLLdbr/w4ZQaJc7JEDA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    arpy
    dulwich
    packaging
    requests
    tomlkit
  ];

  # Loaded by `bst` at runtime via pluginbase, so `buildstream` is always
  # present when imported; drop it here instead of propagating a second
  # `buildstream` closure into consumers that already bundle one.
  pythonRemoveDeps = [ "buildstream" ];

  pythonImportsCheck = [ "buildstream_plugins_community" ];

  passthru = {
    updateScript = gitUpdater { };

    tests.pytest = nixosTests.buildstream-plugins-community;
  };

  meta = {
    changelog = "https://gitlab.com/BuildStream/buildstream-plugins-community/-/blob/${finalAttrs.src.tag}/NEWS";
    description = "BuildStream community plugins";
    homepage = "https://gitlab.com/buildstream/buildstream-plugins-community";
    platforms = lib.platforms.linux;
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ shymega ];
  };
})
