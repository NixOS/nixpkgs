{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  fetchpatch,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchpatch,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  gitMinimal,
  hatchling,
  hypothesis,
  nab-index,
  nab-markersets,
  nab-project,
  nab-provider,
  nab-resolver,
  pytestCheckHook,
  pytest-timeout,
  pytest-xdist,
  respx,
  tomli,
  tomlkit,
  typing-extensions,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "nab";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.22";
=======
<<<<<<< HEAD
  version = "0.0.22";
=======
  version = "0.0.30";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.30";
=======
  version = "0.0.22";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "notatallshaw";
    repo = "nab";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-72epflsXDGc+lmnYc+QE0UqCCP/2gsl4BCzdG6ktrs4=";
  };

=======
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-72epflsXDGc+lmnYc+QE0UqCCP/2gsl4BCzdG6ktrs4=";
  };

=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-jkApKpe0lbETIQHlr6YG/psrTHb0VC3oOP2sD1eeIsM=";
  };

  patches = [
    # Inspect build test environments without inheriting PYTHONPATH
    # Remove with next release.
    (fetchpatch {
      url = "https://github.com/notatallshaw/nab/commit/c453142eb8ae703df8169e7cbd3c483d01ca87ab.patch?full_index=1";
      hash = "sha256-iw8tpfc+/Ts6Eb/DGWp5SgIGZ8K3ZQqSHisHfeUbdco=";
    })
  ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-72epflsXDGc+lmnYc+QE0UqCCP/2gsl4BCzdG6ktrs4=";
  };

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __darwinAllowLocalNetworking = true;

  build-system = [ hatchling ];

  dependencies = [
    nab-index
    nab-markersets
    nab-project
    nab-provider
    nab-resolver
    tomli
    typing-extensions
  ];

  optional-dependencies = {
    inherit (nab-index.optional-dependencies) httpx httpx2;
  };

  nativeCheckInputs = [
    gitMinimal
    hypothesis
    pytestCheckHook
    pytest-timeout
    pytest-xdist
    respx
    tomlkit
    versionCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ gitMinimal ])
  ];

  pythonImportsCheck = [ "nab" ];

  meta = {
    description = "PubGrub-based dependency resolver for Python packages";
    homepage = "https://github.com/notatallshaw/nab";
    changelog = "https://github.com/notatallshaw/nab/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mdaniels5757 ];
    mainProgram = "nab";
  };
})
