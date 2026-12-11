{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyroute2";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.9.7";
=======
<<<<<<< HEAD
  version = "0.9.7";
=======
  version = "0.9.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.9.8";
=======
  version = "0.9.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "svinota";
    repo = "pyroute2";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-vMgEsYChuHc1FjgcEuxpWOMtIvYRvzQvRppivOU9Pvg=";
=======
<<<<<<< HEAD
    hash = "sha256-vMgEsYChuHc1FjgcEuxpWOMtIvYRvzQvRppivOU9Pvg=";
=======
    hash = "sha256-lFlm2gOtf3P/XJkLiIvAyWNOcB7bDGNU4GCA/9dpQ1M=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lFlm2gOtf3P/XJkLiIvAyWNOcB7bDGNU4GCA/9dpQ1M=";
=======
    hash = "sha256-vMgEsYChuHc1FjgcEuxpWOMtIvYRvzQvRppivOU9Pvg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  # Requires root privileges, https://github.com/svinota/pyroute2/issues/778
  doCheck = false;

  pythonImportsCheck = [
    "pyroute2"
    "pyroute2.common"
    "pyroute2.config"
    "pyroute2.ethtool"
    "pyroute2.ipdb"
    "pyroute2.ipset"
    "pyroute2.ndb"
    "pyroute2.nftables"
    "pyroute2.nslink"
    "pyroute2.protocols"
  ];

  postPatch = ''
    patchShebangs util
    make VERSION
  '';

  meta = {
    description = "Python Netlink library";
    homepage = "https://github.com/svinota/pyroute2";
    changelog = "https://github.com/svinota/pyroute2/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license =
      with lib.licenses;
      OR [
        asl20
        gpl2Plus
      ];
    maintainers = with lib.maintainers; [
      fab
      mic92
    ];
    platforms = lib.platforms.unix;
  };
})
