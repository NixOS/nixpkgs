{
  lib,
  buildPythonPackage,
  dnspython,
  fetchFromGitHub,
  fetchpatch,
  octodns,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage rec {
  pname = "octodns-bind";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "octodns";
    repo = "octodns-bind";
    tag = "v${version}";
    hash = "sha256-pqcG39iHXjlL5U2InSkg0J7nhQ0TUK8+aYh6UKddSGU=";
  };

  patches = [
    # Fix SRV record validation test
    (fetchpatch {
      name = "octodns-bind-pull-108.patch";
      url = "https://github.com/octodns/octodns-bind/commit/9393bc013d6bfaa1258f34e484f09f5c6306d477.patch";
      hash = "sha256-BHKS5kci265xvoaMZ0fN7bir2I9mpS15muq4fWg7ruk=";
    })
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Fix invalid TLSA record fixture
    (fetchpatch {
      name = "octodns-bind-pull-120.patch";
      url = "https://github.com/octodns/octodns-bind/commit/d4b0c2124224c52b18e93d81f81785093e1f204f.patch";
      hash = "sha256-TDwJt7+WnxYDysIQsL8uwnxIteSyvsBctLLmXNXGV40=";
      includes = [ "tests/zones/*" ];
    })
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  build-system = [
    setuptools
  ];

  dependencies = [
    octodns
    dnspython
  ];

  env.OCTODNS_RELEASE = 1;

  pythonImportsCheck = [ "octodns_bind" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pytestFlags = [
    # Ignore octoDNS deprecation warnings
    "-W"
    "ignore::DeprecationWarning"
  ];

  meta = {
    description = "RFC compliant (Bind9) provider for octoDNS";
    homepage = "https://github.com/octodns/octodns-bind";
    changelog = "https://github.com/octodns/octodns-bind/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    teams = [ lib.teams.octodns ];
  };
}
