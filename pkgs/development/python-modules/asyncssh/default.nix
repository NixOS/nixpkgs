{
  lib,
  aiofiles,
  bcrypt,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  fido2,
  gssapi,
  ifaddr,
  libsodium,
  openssh,
  openssl,
  pyopenssl,
  pytestCheckHook,
  python-pkcs11,
  setuptools,
  stdenv,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "asyncssh";
  version = "2.24.2-unstable-2026-12-12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ronf";
    repo = "asyncssh";
    rev = "be3d3c20146c87259486600b6d0905ed6b4c2336";
    hash = "sha256-8dtQgJ4AcWJCCOn5qQzA/q9WUYHuRWDI03Q0VJM7EYQ=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cryptography
    typing-extensions
  ];

  buildInputs = [ libsodium ];

  optional-dependencies = {
    bcrypt = [ bcrypt ];
    fido2 = [ fido2 ];
    ifaddr = [ ifaddr ];
    gssapi = [ gssapi ];
    pkcs11 = [ python-pkcs11 ];
    pyOpenSSL = [ pyopenssl ];
  };

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    aiofiles
    openssh
    openssl
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  patches = [
    # Reverts https://github.com/ronf/asyncssh/commit/4b3dec994b3aa821dba4db507030b569c3a32730
    #
    # This changed the test to avoid setting the sticky bit
    # because that's not allowed for plain files in FreeBSD.
    # However that broke the test on NixOS, failing with
    # "Operation not permitted"
    ./fix-sftp-chmod-test-nixos.patch
  ];

  disabledTests = [
    # SFTP copy ends up with an empty file on ZFS
    "test_copy_max_requests"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Requires network access
    "test_canonicalize_failure"
  ];

  pythonImportsCheck = [ "asyncssh" ];

  meta = {
    description = "Asynchronous SSHv2 Python client and server library";
    homepage = "https://asyncssh.readthedocs.io/";
    changelog = "https://github.com/ronf/asyncssh/blob/${finalAttrs.src.rev}/docs/changes.rst";
    license =
      with lib.licenses;
      OR [
        epl20
        gpl2Plus
      ];
    maintainers = [ ];
  };
})
