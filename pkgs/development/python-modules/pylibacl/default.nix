{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build
  acl,
  setuptools,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pylibacl";
  version = "0.7.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "iustin";
    repo = "pylibacl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5R8/U9RNRO+z/SVoiT4pWKV13SP85IFI47w9oCL8Mrw=";
  };

  build-system = [ setuptools ];

  # Tests require POSIX ACL xattrs`setxattr` is blocked by `filter-syscalls`with EOPNOTSUPP
  # and a mapped `root` UID `u:root:rw` fails inside the sandbox user namespace with EINVAL
  # To run the full test suite unsafely (requires a nix trusted user or sudo):
  #   nix-build -E '(import ./. {}).python3Packages.pylibacl.overridePythonAttrs { doCheck = true; }' --option filter-syscalls false --option sandbox false
  doCheck = false;

  nativeCheckInputs = [ pytestCheckHook ];

  buildInputs = [ acl ];

  meta = {
    changelog = "https://github.com/iustin/pylibacl/blob/${finalAttrs.src.rev}/NEWS.md";
    description = "Python extension module for POSIX ACLs";
    longDescription = ''
      It can be used to query, list, add, and remove ACLs from files and directories under operating systems that support them.
    '';
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ phanirithvij ];
  };
})
