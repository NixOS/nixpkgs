{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  base58,
<<<<<<< HEAD
<<<<<<< HEAD
  bitstring,
=======
<<<<<<< HEAD
  bitstring,
=======
  bitstring_4,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bitstring_4,
=======
  bitstring,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  coincurve,
  cryptography,
  pysocks,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "pyln-proto";
  version = "26.06.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ElementsProject";
    repo = "lightning";
    tag = "v${version}";
    hash = "sha256-NMy7nr2xfP7JX2QY/zYvnxWQYtyhcb2uvqGljyTgYjM=";
  };

  postUnpack = ''
    sourceRoot=$sourceRoot/contrib/pyln-proto
  '';

  # Upstream uses this fork for Python 3.14 wheels; nixpkgs builds coincurve
  # from source and does not need the fork.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'coincurve-cp314-fix' 'coincurve'
  '';

  build-system = [ hatchling ];

  pythonRelaxDeps = [ "coincurve" ];

  dependencies = [
    base58
<<<<<<< HEAD
<<<<<<< HEAD
    bitstring
=======
<<<<<<< HEAD
<<<<<<< HEAD
    bitstring
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Uses bitstring.ConstBitStream, which was removed in bitstring 5.
    # Upstream pins bitstring 4.4.0 in uv.lock; switch back to bitstring
    # once pyln-proto supports bitstring 5.
    bitstring_4
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    bitstring
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    coincurve
    cryptography
    pysocks
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonNamespaces = [ "pyln" ];

  pythonImportsCheck = [ "pyln.proto" ];

  meta = {
    description = "Lightning Network protocol library for testing and tooling";
    homepage = "https://github.com/ElementsProject/lightning/tree/master/contrib/pyln-proto";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ prusnak ];
  };
}
