{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cpc";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "kasper9n";
    repo = "cpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-468bRdyFtysq4y0TtXkoqNi+B6eMtgS7sVQGdH6r02o=";
  };

  cargoHash = "sha256-jiskOOwicCI21ONOfeCRhbc1MEiWy56qJc0m22Yse1g=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  meta = {
    mainProgram = "cpc";
    description = "Text calculator with support for units and conversion";
    homepage = "https://github.com/kasper9n/cpc";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      s0me1newithhand7s
    ];
  };
})
