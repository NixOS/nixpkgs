{
  lib,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "files-cli";
  version = "2.15.666";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    repo = "files-cli";
    owner = "files-com";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PLqiMf0KpVYe4zYrWRNcbG4t1SXz2wnjktevW2jDoTc=";
  };

  vendorHash = "sha256-tOebkoTYSfaCvL2MUvrFNHKNJ/OYIzN9Q/qGqZyxH74=";

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Files.com Command Line App for Windows, Linux, and macOS";
    homepage = "https://developers.files.com";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "files-cli";
  };

})
