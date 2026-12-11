{
  buildOctavePackage,
  lib,
  fetchFromGitHub,
  zip,
  unzip,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

buildOctavePackage rec {
  pname = "datatypes";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.6.2";
=======
<<<<<<< HEAD
  version = "1.6.2";
=======
  version = "1.6.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.6.3";
=======
  version = "1.6.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "pr0m1th3as";
    repo = "datatypes";
    tag = "release-${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-pwIpg3FukJ9vtQMyagadJcXqBwJVdKreZRCwZCg8Hqk=";
=======
<<<<<<< HEAD
    hash = "sha256-pwIpg3FukJ9vtQMyagadJcXqBwJVdKreZRCwZCg8Hqk=";
=======
    hash = "sha256-Qp7byJKnJBJ7ThoYsEDREJgDgLe+iZ53ilk7mB9gxAs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Qp7byJKnJBJ7ThoYsEDREJgDgLe+iZ53ilk7mB9gxAs=";
=======
    hash = "sha256-pwIpg3FukJ9vtQMyagadJcXqBwJVdKreZRCwZCg8Hqk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeOctavePkgTestInputs = [
    zip
    unzip
    writableTmpDirAsHomeHook
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=release-(.*)" ]; };

  meta = {
    homepage = "https://gnu-octave.github.io/packages/datatypes/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ravenjoad ];
    description = "Extra data types for GNU Octave";
  };
}
