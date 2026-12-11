{
  lib,
  buildPythonPackage,
  fetchFromGitLab,
  cargo,
  hatch-requirements-txt,
  hatch-rs,
  hatch-vcs,
  hatchling,
  pkg-config,
  rustPlatform,
  rustc,
  rust-jemalloc-sys,
  zstd,
  nix-update-script,
  pkgs,
}:

buildPythonPackage (finalAttrs: {
  pname = "swh-mosaic";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.8.2";
=======
<<<<<<< HEAD
  version = "0.8.2";
=======
  version = "0.8.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.8.3";
=======
  version = "0.8.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitLab {
    domain = "gitlab.softwareheritage.org";
    group = "swh";
    owner = "devel";
    repo = "swh-mosaic";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-t4awnyUSwsmPR7o22oaFmV1RF8AaxqiZWc1p1PEqmdM=";
=======
<<<<<<< HEAD
    hash = "sha256-t4awnyUSwsmPR7o22oaFmV1RF8AaxqiZWc1p1PEqmdM=";
=======
    hash = "sha256-bj12eJ46YwPoyrUIyX6JkjBE0QeL/q+eRN7KERDAatY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-bj12eJ46YwPoyrUIyX6JkjBE0QeL/q+eRN7KERDAatY=";
=======
    hash = "sha256-t4awnyUSwsmPR7o22oaFmV1RF8AaxqiZWc1p1PEqmdM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZdTSPOsq2V7B2jMVjqaSKxWt98HhCuVgKakjdImdtn4=";
=======
<<<<<<< HEAD
    hash = "sha256-ZdTSPOsq2V7B2jMVjqaSKxWt98HhCuVgKakjdImdtn4=";
=======
    hash = "sha256-Rc9TLY6f/Io+VlnTWnWVnsphneyv3diSIKjEKBYcm2s=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Rc9TLY6f/Io+VlnTWnWVnsphneyv3diSIKjEKBYcm2s=";
=======
    hash = "sha256-ZdTSPOsq2V7B2jMVjqaSKxWt98HhCuVgKakjdImdtn4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    cargo
    hatch-requirements-txt
    hatch-rs
    hatch-vcs
    hatchling
    pkg-config
    rustc
  ];

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
  ];

  buildInputs = [
    rust-jemalloc-sys
    zstd
  ];

  pythonImportsCheck = [
    "swh.mosaic"
  ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
    PKG_CONFIG_PATH = lib.makeSearchPathOutput "dev" "lib/pkgconfig" [
      pkgs.zstd
    ];
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "MOdular Storage of Archived and Indexed Contents from Software Heritage";
    homepage = "https://gitlab.softwareheritage.org/swh/devel/swh-mosaic";
    changelog = "https://gitlab.softwareheritage.org/swh/devel/swh-mosaic/-/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ drupol ];
  };
})
