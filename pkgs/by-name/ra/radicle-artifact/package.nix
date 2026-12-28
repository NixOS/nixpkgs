{
  lib,
  rustPlatform,
  fetchFromRadicle,
  pkg-config,
  aws-lc,
  libgit2_2,
  stdenv,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "radicle-artifact";
  version = "0.25.0";

  __structuredAttrs = true;

  src = fetchFromRadicle {
    seed = "radicle.norman.life";
    repo = "z4VYyJ9KuwMNkXGQnmKuGPGKw3inv";
    tag = "releases/${finalAttrs.version}";
    hash = "sha256-791YRYrjfinkJyZO4OcplmX8WNAnKpRZw6g3HqbSVgU=";
  };

  cargoHash = "sha256-SHEKcSYEfHnfmfZshZXgAD6FhDrxHrBoqosE+n+8WBg=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    libgit2_2
  ];

  nativeCheckInputs = [ gitMinimal ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # tests segfault on darwin
  doCheck = !stdenv.hostPlatform.isDarwin;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Secure artifact distribution for Radicle";
    homepage = "https://radicle.network/nodes/radicle.norman.life/rad:z4VYyJ9KuwMNkXGQnmKuGPGKw3inv";
    changelog = "https://radicle.network/nodes/radicle.norman.life/rad:z4VYyJ9KuwMNkXGQnmKuGPGKw3inv/tree/CHANGELOG.md";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    teams = [ lib.teams.radicle ];
    mainProgram = "rad-artifact";
  };
})
