{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdbook-d2";
  version = "0.3.11";

  src = fetchFromGitHub {
    owner = "danieleades";
    repo = "mdbook-d2";
    rev = "v${finalAttrs.version}";
    hash = "sha256-8XmPQ/+HjlvYFYvZ0XeNp7UW9SCDolo2ij0mMrc0C+4=";
  };

  cargoHash = "sha256-S+fU5otT0UYQaGO3V2Pw3G0DLmUcj/xz/zSfk2VvL60=";
  doCheck = false;

  meta = {
    description = "D2 diagram generator plugin for MdBook";
    mainProgram = "mdbook-d2";
    homepage = "https://github.com/danieleades/mdbook-d2";
    changelog = "https://github.com/danieleades/mdbook-d2/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ matthiasbeyer ];
  };
})
