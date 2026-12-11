{
  lib,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  protobuf,
  openssl,
  zlib,
  nix-update-script,
  cloud-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "seconlay";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-14";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-14";
=======
  version = "0-unstable-2026-12-09";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-09";
=======
  version = "0-unstable-2026-11-14";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitLab {
    group = "alasca.cloud";
    owner = "scl";
    repo = "scl-management";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "b28c06cfeaad0ca8477b3104c851fd395a890103";
    hash = "sha256-apkl8cAQtUI/iQi/N1ZRHP4T4UG9ZMurhVYaoZNgRjE=";
=======
<<<<<<< HEAD
    rev = "b28c06cfeaad0ca8477b3104c851fd395a890103";
    hash = "sha256-apkl8cAQtUI/iQi/N1ZRHP4T4UG9ZMurhVYaoZNgRjE=";
=======
    rev = "3875c791cd2c7c583b2d563fae7629008f03a010";
    hash = "sha256-NoaXuI+3rV0y8Sr16JaXs3Ug6gCrP+jX8wlKbeqbGU4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "3875c791cd2c7c583b2d563fae7629008f03a010";
    hash = "sha256-NoaXuI+3rV0y8Sr16JaXs3Ug6gCrP+jX8wlKbeqbGU4=";
=======
    rev = "b28c06cfeaad0ca8477b3104c851fd395a890103";
    hash = "sha256-apkl8cAQtUI/iQi/N1ZRHP4T4UG9ZMurhVYaoZNgRjE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoHash = "sha256-njFKZScbr+owYMsqvDwdDnwd4hzxHcPqPoElF0U1u7c=";

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    openssl
    zlib
  ];

  nativeCheckInputs = [ cloud-utils ];
  doCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Minimal IaaS system with strong tenant separation and small TCB";
    longDescription = ''
      Seconlay (commonly abbreviated as SCL) is a minimal IaaS system built in Rust with strong tenant separation and small TCB.
      It is intended for providing an easy-to-use API to manage a VM-based separation layer underlying to user-facing infrastructure such as tenant-specific Kubernetes clusters.
    '';
    homepage = "https://alasca.cloud/projects/seconlay/";
    license = lib.licenses.eupl12;
    maintainers = with lib.maintainers; [
      malik
      messemar
    ];
    mainProgram = "sclctl";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
