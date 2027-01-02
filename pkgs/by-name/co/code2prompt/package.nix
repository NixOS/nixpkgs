{
  lib,
  fetchFromGitHub,
  rustPlatform,
  libgit2,
  pkg-config,
  openssl,
  perl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "code2prompt";
  version = "4.3.0";

  src = fetchFromGitHub {
    owner = "mufeedvh";
    repo = "code2prompt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Fko8ixlDOCoz9akkGGBTUoBOvVWVznrOrWSIfTME8uY=";
  };

  cargoHash = "sha256-hT+AptIkymJZv4ApVX0i/oY85nmF5NW047GfdIVFG34=";

  nativeBuildInputs = [
    pkg-config
    perl
  ];

  buildInputs = [
    libgit2
    openssl
  ];

  meta = {
    description = "CLI tool that converts your codebase into a single LLM prompt with a source tree, prompt templating, and token counting";
    homepage = "https://github.com/mufeedvh/code2prompt";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ heisfer ];
    mainProgram = "code2prompt";
  };
})
