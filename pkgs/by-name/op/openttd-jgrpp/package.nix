{
  lib,
  fetchFromGitHub,
  nix-update-script,
  openttd,
  zstd,
}:

openttd.overrideAttrs (
  finalAttrs: oldAttrs: {
    pname = "openttd-jgrpp";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "0.73.5";
=======
<<<<<<< HEAD
    version = "0.73.5";
=======
    version = "0.74.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "0.74.0";
=======
    version = "0.73.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    src = fetchFromGitHub {
      owner = "JGRennison";
      repo = "OpenTTD-patches";
      tag = "jgrpp-${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-V5o2hkk2QNXy6GcmV6nuVuBQQfHdRLZhrW35VEasuF8=";
    };

=======
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-V5o2hkk2QNXy6GcmV6nuVuBQQfHdRLZhrW35VEasuF8=";
    };

=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-bkoxpndR6eUoKotKaPKXZ5BG4Xza2DtBF4NL5wmLxH0=";
    };

    # openttd's CMake 4.5 fix is already in this source
    patches = [ ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      hash = "sha256-V5o2hkk2QNXy6GcmV6nuVuBQQfHdRLZhrW35VEasuF8=";
    };

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    buildInputs = oldAttrs.buildInputs ++ [ zstd ];

    buildFlags = [
      "all"
      "openttd_test"
    ];

    passthru = oldAttrs.passthru // {
      updateScript = nix-update-script {
        extraArgs = [
          "--version-regex"
          "jgrpp-(.*)"
        ];
      };
    };

    meta = oldAttrs.meta // {
      description = "OpenTTD with JGR's patch pack";
      homepage = "https://github.com/JGRennison/OpenTTD-patches";
      changelog = "https://github.com/JGRennison/OpenTTD-patches/blob/${finalAttrs.src.tag}/jgrpp-changelog.md";
      maintainers = with lib.maintainers; [ artifycz ];
      downloadPage = "https://github.com/JGRennison/OpenTTD-patches/releases";
    };
  }
)
