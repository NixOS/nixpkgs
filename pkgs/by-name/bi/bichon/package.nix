{
  lib,
  fetchFromGitHub,
  rustPlatform,
  fetchPnpmDeps,
  pnpm_11,
  pnpmConfigHook,
  nodejs,
  aws-lc,
  openssl,
  zstd,
  pkg-config,
  versionCheckHook,
  nix-update-script,
}:
let
  pnpm = pnpm_11;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bichon";
  version = "2.5.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rustmailer";
    repo = "bichon";
    tag = finalAttrs.version;
    hash = "sha256-Y2L0OzUuvxqrfImGKaNtv3fSevwzKyrL/9egdnxVg1c=";
  };

  cargoHash = "sha256-OXhBiY+C+XhjJZRjsv6Nq3mXl5QwMAIGsq7Plfbj3s4=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    sourceRoot = "${finalAttrs.src.name}/web";
    fetcherVersion = 4;
    hash = "sha256-Ra259vFW79PiHCRwx+mdhLUSS3Np3rE7cq1Pzc3w0XE=";
  };
  pnpmRoot = "web";

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    pkg-config
  ];

  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  env.GIT_HASH = finalAttrs.src.rev;

  # Remove jemalloc override from nixpkgs, since tikv-jemalloc-sys fails to build with it
  postConfigure = ''
    unset JEMALLOC_OVERRIDE
  '';

  preBuild = ''
    # Build web frontend before rust build
    pushd web
    pnpm run build
    popd

    # Just sets the GIT_HASH variable for builds, we set it above so we don't need git
    rm crates/server/build.rs
  '';

  # The tests are flaky and some require the network
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  # `bichon-server` doesn't have a `--version` option but `bichon-cli` does.
  versionCheckProgram = "${placeholder "out"}/bin/bichon-cli";

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/rustmailer/bichon/releases/tag/${finalAttrs.version}";
    description = "Lightweight, high-performance Rust email archiver with WebUI";
    homepage = "https://github.com/rustmailer/bichon";
    license = with lib.licenses; [ agpl3Only ];
    maintainers = with lib.maintainers; [ pyrox0 ];
    mainProgram = "bichon-server";
    platforms = lib.platforms.linux;
  };
})
