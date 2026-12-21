{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  curl,
  sqlite,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-index";
  version = "0.1.12";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "NixOS";
    repo = "nix-index";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PlKiItMXd3vvJ+cJ++qkv1x+/NLnJOfL8I6TiVue0eM=";
  };

  cargoHash = "sha256-5dc7AazqAnI0wwLTUS5slAP45cwJQMSVRYg6SBlnOao=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    openssl
    curl
    sqlite
  ];

  postInstall = ''
    substituteInPlace command-not-found.sh \
      --subst-var out
    install -Dm555 command-not-found.sh -t $out/etc/profile.d
    substituteInPlace command-not-found.nu \
      --subst-var out
    install -Dm555 command-not-found.nu -t $out/etc/profile.d
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Files database for nixpkgs";
    homepage = "https://github.com/NixOS/nix-index";
    changelog = "https://github.com/NixOS/nix-index/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      bennofs
      ncfavier
    ];
    mainProgram = "nix-index";
  };
})
