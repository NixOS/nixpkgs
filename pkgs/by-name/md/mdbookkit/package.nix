{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libgit2,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdbookkit";
  version = "3.0.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tonywu6";
    repo = "mdbookkit";
    # This applies to mdbook-permalinks as well
    tag = "mdbook-rustdoc-links-v${finalAttrs.version}";
    hash = "sha256-WvdQNVQpaHmWuj7ihLtMrnak3+uwl0r3hfBz7SG2Hfg=";
  };

  cargoHash = "sha256-d7IZQFCTX4nSy9nKArpkF2gYbLxtKr/XqUhFuDfIZ7o=";

  cargoBuildFlags = [
    "-p"
    "mdbook-permalinks"
    "-p"
    "mdbook-rustdoc-links"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libgit2
  ];

  # Tests either require git or internet access
  doCheck = false;

  meta = {
    description = "Quality-of-life plugins for mdBook projects";
    homepage = "https://docs.tonywu.dev/mdbookkit/";
    changelog = [
      "https://docs.tonywu.dev/mdbookkit/rustdoc-links/CHANGELOG"
      "https://docs.tonywu.dev/mdbookkit/permalinks/CHANGELOG"
    ];
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ pluiedev ];
  };
})
