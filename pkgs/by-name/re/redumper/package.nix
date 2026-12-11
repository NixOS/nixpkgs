{
  lib,
  fetchFromGitHub,
  cmake,
  ctestCheckHook,
  gtest,
  llvmPackages,
  ninja,
  nix-update-script,
  versionCheckHook,
}:

llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "redumper";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "778";
=======
<<<<<<< HEAD
  version = "778";
=======
  version = "779";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "779";
=======
  version = "778";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "superg";
    repo = "redumper";
    tag = "b${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-+jpi2g7oHJqQrgKFB8Nk1nTvsqrQzvcPAKus61wf6r4=";
=======
<<<<<<< HEAD
    hash = "sha256-+jpi2g7oHJqQrgKFB8Nk1nTvsqrQzvcPAKus61wf6r4=";
=======
    hash = "sha256-ogSIs+QDVVuRec5lrYivwOrdWUFEYO24EIM2k2s19sM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ogSIs+QDVVuRec5lrYivwOrdWUFEYO24EIM2k2s19sM=";
=======
    hash = "sha256-+jpi2g7oHJqQrgKFB8Nk1nTvsqrQzvcPAKus61wf6r4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cmake
    ninja
    llvmPackages.clang-tools
  ];

  # https://github.com/superg/redumper/blob/main/.github/workflows/cmake.yml
  cmakeFlags = [
    (lib.cmakeFeature "REDUMPER_VERSION_BUILD" finalAttrs.src.tag)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_GOOGLETEST" "${gtest.src}")
    # upstream links statically on Linux by default
    (lib.cmakeFeature "REDUMPER_LINKER_FLAGS" "")
  ];

  doCheck = true;
  nativeCheckInputs = [ ctestCheckHook ];
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "b(\\d+)"
    ];
  };

  meta = {
    description = "Low level CD dumper utility";
    homepage = "https://github.com/superg/redumper";
    changelog = "https://github.com/superg/redumper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      hughobrien
      keenanweaver
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "redumper";
  };
})
