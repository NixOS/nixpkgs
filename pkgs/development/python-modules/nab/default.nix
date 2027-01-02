{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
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
  version = "0.0.30";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "notatallshaw";
    repo = "nab";
    tag = "v${finalAttrs.version}";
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
