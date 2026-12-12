{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  nodejs,
  pkg-config,
  sqlite,
  zstd,
  pnpm_12,
  pnpmConfigHook,
  fetchPnpmDeps,
  nix-update-script,
}:

let
  pnpm = pnpm_12;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tagmail";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "micheljung";
    repo = "tagmail";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OG6oQe0PfEoUncu4uBDoZY9jo/qb9R3JNUFPJek8abQ=";
  };

  postPatch = ''
    substituteInPlace Cargo.toml --replace-fail 'rust-version = "1.100"' 'rust-version = "1.99"'
  '';

  cargoHash = "sha256-UVi38Uy9oROlHcV1IPsnlYdZ7NE6cKzl9bczyp4Y0zU=";
  cargoBuildFlags = [
    "--package"
    "tagmail-api-server"
  ];
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    sqlite
    zstd
  ];

  # The bundled jemalloc is compiled with the allocator settings from .cargo/config.toml
  preBuild = ''
    unset JEMALLOC_OVERRIDE
  '';

  doCheck = false;

  web = stdenv.mkDerivation {
    pname = "tagmail-web";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      nodejs
      pnpm
      pnpmConfigHook
    ];
    pnpmWorkspaces = [ "@tagmail/web..." ];
    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs.web)
        pname
        version
        src
        pnpmWorkspaces
        ;
      inherit pnpm;
      fetcherVersion = 4;
      hash = "sha256-sHCRm1ZUa/7MZmSZi92GVUAdEcrAH/hmc6JsFd1sSek=";
    };

    buildPhase = ''
      runHook preBuild
      pnpm --filter @tagmail/web exec svelte-kit sync
      pnpm --filter @tagmail/web build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      cp -r web/build $out
      runHook postInstall
    '';
  };

  # The server serves `web` next to its binary
  postInstall = ''
    ln -s ${finalAttrs.web} $out/bin/web
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Self-hosted Gmail-like IMAP client: sync server and web app";
    homepage = "https://github.com/micheljung/tagmail";
    changelog = "https://github.com/micheljung/tagmail/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "tagmail-server";
    maintainers = with lib.maintainers; [ micheljung ];
    platforms = lib.platforms.linux;
  };
})
