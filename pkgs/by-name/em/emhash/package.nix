{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "emhash";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.0";
=======
<<<<<<< HEAD
  version = "1.3.0";
=======
  version = "1.4.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.1";
=======
  version = "1.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ktprime";
    repo = "emhash";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-qBKAC+bL7WkqihRqDbgScbHedUOIOEDlEhdRaY3mugo=";
=======
<<<<<<< HEAD
    hash = "sha256-qBKAC+bL7WkqihRqDbgScbHedUOIOEDlEhdRaY3mugo=";
=======
    hash = "sha256-HYZkdiFQJxm5Z5HNHQst4qJSRajlGZSxzgqvtjlluDQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-HYZkdiFQJxm5Z5HNHQst4qJSRajlGZSxzgqvtjlluDQ=";
=======
    hash = "sha256-qBKAC+bL7WkqihRqDbgScbHedUOIOEDlEhdRaY3mugo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ];

  cmakeFlags = [
    # By default, it will try to build various targets,
    # but we only care about the headers copied by the install target.
    "-DWITH_BENCHMARKS=Off"
    "-DWITH_EXAMPLES=Off"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/ktprime/emhash";
    changelog = "https://github.com/ktprime/emhash/releases/tag/v${finalAttrs.version}";
    description = "Fast and memory efficient c++ flat hash map/set";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kilyanni ];
    platforms = lib.platforms.all;
  };
})
