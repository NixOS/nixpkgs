{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchPypi,
  onlykey-cli,
}:

let
  # onlykey requires a patched version of libagent
  lib-agent = python3Packages.libagent.overridePythonAttrs (old: rec {
    pname = "lib-agent";
    version = "1.0.9";

    src = fetchFromGitHub {
      owner = "trustcrypto";
      repo = "lib-agent";
      tag = "v${version}";
      hash = "sha256-bvX2zgzgeY22BYxBN5wOUX1TULEW6z01fH4cuPjCcec=";
    };

    dependencies = old.dependencies ++ [
      python3Packages.ecdsa
      python3Packages.pycryptodome
    ];

    pythonImportsCheck = [
      "libagent"
      "libagent.device.onlykey"
    ];

    meta = old.meta // {
      description = "Using OnlyKey as hardware SSH and GPG agent";
      homepage = "https://github.com/trustcrypto/lib-agent";
      changelog = "https://github.com/trustcrypto/lib-agent/releases/tag/v${version}";
      maintainers = with lib.maintainers; [ kalbasit ];
    };
  });
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "onlykey-agent";
  version = "1.1.17";
  pyproject = true;

  src = fetchPypi {
    pname = "onlykey_agent";
    inherit (finalAttrs) version;
    hash = "sha256-aqaIryWdfd56IR1Uz8vLeV2QUK3CgNXjGqPMApn3+HQ=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = [
    lib-agent
    onlykey-cli
  ];

  # move the python library into the sitePackages.
  postInstall = ''
    mkdir $out/${python3Packages.python.sitePackages}/onlykey_agent
    mv $out/bin/onlykey_agent.py $out/${python3Packages.python.sitePackages}/onlykey_agent/__init__.py
    chmod a-x $out/${python3Packages.python.sitePackages}/onlykey_agent/__init__.py
  '';

  # no tests
  doCheck = false;
  pythonImportsCheck = [ "onlykey_agent" ];

  meta = {
    description = "Middleware that lets you use OnlyKey as a hardware SSH/GPG device";
    homepage = "https://github.com/trustcrypto/onlykey-agent";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [ kalbasit ];
    mainProgram = "onlykey-agent";
  };
})
