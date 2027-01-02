{
  lib,
  python3Packages,
  fetchPypi,
  nodejs-slim,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "onlykey-cli";
  version = "1.3.1";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "onlykey";
    hash = "sha256-d11gAq0da3ABpFbJWb9RxWtZxy95tCkX6JcyZcKKje4=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  pythonRemoveDeps = [
    "Cython" # don't know why cython is listed as a runtime dependency, let's just remove it
  ];

  dependencies =
    with python3Packages;
    [
      aenum
      ecdsa
      hidapi
      onlykey-solo-python
      prompt-toolkit
      pynacl
      six
    ]
    # age-plugin-onlykey is always installed, so pull in its extra as well
    ++ [
      cryptography
      kyber-py
    ];

  # Importing post-quantum OpenPGP keys runs a bundled openpgp.js through node
  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ nodejs-slim ])
  ];

  # Requires having the physical onlykey (a usb security key)
  doCheck = false;
  dontCheckPythonMetadata = true;
  pythonImportsCheck = [
    "onlykey.client"
    "onlykey.age_plugin.cli"
  ];

  meta = {
    description = "OnlyKey client and command-line tool";
    mainProgram = "onlykey-cli";
    homepage = "https://github.com/trustcrypto/python-onlykey";
    changelog = "https://github.com/trustcrypto/python-onlykey/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ranfdev ];
  };
})
