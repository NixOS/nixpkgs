{
  lib,
  python3,
  fetchFromGitHub,
  unstableGitUpdater,
}:

python3.pkgs.buildPythonApplication {
  pname = "renode-dts2repl";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
  version = "0-unstable-2026-12-10";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-10";
=======
  version = "0-unstable-2026-12-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "antmicro";
    repo = "dts2repl";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "e0c6e26ef9251635405d61b1d878fb29f3acc0eb";
    hash = "sha256-vtGCPIAEm+PE6QN7hv7CrGkaLk/2xpFEwt1kkHy/E1k=";
=======
<<<<<<< HEAD
    rev = "e0c6e26ef9251635405d61b1d878fb29f3acc0eb";
    hash = "sha256-vtGCPIAEm+PE6QN7hv7CrGkaLk/2xpFEwt1kkHy/E1k=";
=======
    rev = "65c610379a9c3b5dfdf11c1736da955299b4d907";
    hash = "sha256-kS3iET3uFLyrXekO1L5M1RCiFRdfW6cNoq8gu7dgz54=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "65c610379a9c3b5dfdf11c1736da955299b4d907";
    hash = "sha256-kS3iET3uFLyrXekO1L5M1RCiFRdfW6cNoq8gu7dgz54=";
=======
    rev = "e0c6e26ef9251635405d61b1d878fb29f3acc0eb";
    hash = "sha256-vtGCPIAEm+PE6QN7hv7CrGkaLk/2xpFEwt1kkHy/E1k=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    python3.pkgs.setuptools
    python3.pkgs.wheel
  ];

  pythonImportsCheck = [ "dts2repl" ];

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tool for converting device tree sources into Renode's .repl files";
    homepage = "https://github.com/antmicro/dts2repl";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
    mainProgram = "dts2repl";
  };
}
