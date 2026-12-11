{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  base58,
  bitstring_4,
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
    # Uses bitstring.ConstBitStream, which was removed in bitstring 5.
    # Upstream pins bitstring 4.4.0 in uv.lock; switch back to bitstring
    # once pyln-proto supports bitstring 5.
    bitstring_4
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
