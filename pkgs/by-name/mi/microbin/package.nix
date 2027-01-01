{
  fetchFromGitHub,
  lib,
  oniguruma,
  openssl,
  pkg-config,
  rustPlatform,
  nix-update-script,
  sqlite,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "microbin";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "szabodanika";
    repo = "microbin";
    rev = "v${finalAttrs.version}";
    hash = "sha256-tfCSMDXncYtFrexC9nMkFV4/NOL3OoeAD5h8IzjeCAU=";
  };

  cargoHash = "sha256-0Lcl88KrxVJhwA5pfDIL3jkJcJJCvPK1jkM+bXHl/fg=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    oniguruma
    openssl
    sqlite
    zstd
  ];

  env = {
    OPENSSL_NO_VENDOR = true;
    RUSTONIG_SYSTEM_LIBONIG = true;
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tiny, self-contained, configurable paste bin and URL shortener written in Rust";
    homepage = "https://github.com/szabodanika/microbin";
    changelog = "https://github.com/szabodanika/microbin/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ novalkun ];
    mainProgram = "microbin";
  };
})
