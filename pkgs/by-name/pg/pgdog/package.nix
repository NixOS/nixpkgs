{
  aws-lc,
  bison,
  lib,
  clangStdenv,
  fetchFromGitHub,
  flex,
  icu,
  openssl,
  perl,
  pkg-config,
  readline,
  rustPlatform,
  rust-jemalloc-sys-unprefixed,
  useMoldLinker,
  versionCheckHook,
  withMold ? with clangStdenv.hostPlatform; isLinux,
  zlib,
}:
let
  stdenv = if withMold then useMoldLinker clangStdenv else clangStdenv;
in
rustPlatform.buildRustPackage.override { inherit stdenv; } (finalAttrs: {
  pname = "pgdog";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.1.66";
=======
<<<<<<< HEAD
  version = "0.1.66";
=======
  version = "0.1.68";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.1.68";
=======
  version = "0.1.66";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "pgdogdev";
    repo = "pgdog";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-O9nIoKGKwYnbLLg4Ms6EDdopyrzwoFdm2s/ujDWm+U4=";
  };

  cargoHash = "sha256-gRMbEVQg/GpA6Pjjdo+hDKRnfX5yBMukr5wc++mM5HY=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-Cs1hXr2nuaPE40KXa6XVAVk8uHv2gWo3ehtCgc6Vxc4=";
  };

  cargoHash = "sha256-re6kVoq+gUgNaHtSTtNfQZVgHnU4mY3rfMUbVNI7i1w=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-O9nIoKGKwYnbLLg4Ms6EDdopyrzwoFdm2s/ujDWm+U4=";
  };

  cargoHash = "sha256-gRMbEVQg/GpA6Pjjdo+hDKRnfX5yBMukr5wc++mM5HY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # Hardcoded paths for C compiler and linker
  postPatch = ''
    rm .cargo/config.toml
  '';

  env.RUSTFLAGS = "--cfg tokio_unstable";
  cargoBuildFlags = [
    "--package"
    "pgdog"
  ];

  nativeBuildInputs = [
    bison
    flex
    perl
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    icu
    openssl
    readline
    zlib
    rust-jemalloc-sys-unprefixed
  ];

  # Several tests rely on networking
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "PostgreSQL connection pooler, load balancer, and database sharder";
    homepage = "https://pgdog.dev/";
    changelog = "https://github.com/pgdogdev/pgdog/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "pgdog";
    maintainers = with lib.maintainers; [ EpicEric ];
    platforms = lib.platforms.all;
  };
})
