{
  lib,
  stdenv,
  python3,
  fetchPypi,
  openssl,
  # Many Salt modules require various Python modules to be installed,
  # passing them in this array enables Salt to find them.
  extraInputs ? [ ],
  nixosTests,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "salt";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3008.5";
=======
<<<<<<< HEAD
  version = "3008.5";
=======
  version = "3008.6";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3008.6";
=======
  version = "3008.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  format = "setuptools";

  src = fetchPypi {
    inherit (finalAttrs) pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Alner9YB14NyHlqo7RBnfYxNbMEvXeF0ma9xWQ1ZMxU=";
=======
<<<<<<< HEAD
    hash = "sha256-Alner9YB14NyHlqo7RBnfYxNbMEvXeF0ma9xWQ1ZMxU=";
=======
    hash = "sha256-OyYBbzBAPy+c1refZ5g+kIy6iVjn7MocA3/eEpnm8m8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-OyYBbzBAPy+c1refZ5g+kIy6iVjn7MocA3/eEpnm8m8=";
=======
    hash = "sha256-Alner9YB14NyHlqo7RBnfYxNbMEvXeF0ma9xWQ1ZMxU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    ./fix-libcrypto-loading.patch
  ];

  postPatch = ''
    substituteInPlace "salt/utils/rsax931.py" \
      --subst-var-by "libcrypto" "${lib.getLib openssl}/lib/libcrypto${stdenv.hostPlatform.extensions.sharedLibrary}"

    # Don't require optional dependencies on Darwin, let's use
    # `extraInputs` like on any other platform
    echo -n > "requirements/darwin.txt"

    # Fix duplicated script in bin and scripts:
    # FileExistsError: File already exists: /nix/store/...-salt-3008.0/bin/salt
    # See https://github.com/pypa/installer/pull/170 and https://github.com/saltstack/salt/issues/65083
    substituteInPlace "tools/pkg/salt_build_backend.py" \
      --replace-fail 'get_scripts(dist=None):' $'get_scripts(dist=None):\n    return []'
  '';

  propagatedBuildInputs =
    with python3.pkgs;
    [
      cryptography
      distro
      jinja2
      jmespath
      looseversion
      markupsafe
      msgpack
      packaging
      psutil
      pycryptodomex
      pyyaml
      pyzmq
      requests
      tornado
    ]
    ++ extraInputs;

  # Don't use fixed dependencies on Darwin
  env.USE_STATIC_REQUIREMENTS = "0";

  # The tests fail due to socket path length limits at the very least;
  # possibly there are more issues but I didn't leave the test suite running
  # as is it rather long.
  doCheck = false;

  passthru.tests.nixos = nixosTests.salt;

  meta = {
    homepage = "https://saltproject.io/";
    changelog = "https://docs.saltproject.io/en/latest/topics/releases/${finalAttrs.version}.html";
    description = "Portable, distributed, remote execution and configuration management system";
    maintainers = with lib.maintainers; [ Flakebi ];
    license = lib.licenses.asl20;
  };
})
