{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "wego";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "schachmat";
    repo = "wego";
    tag = finalAttrs.version;
    hash = "sha256-JUiVYHgXMhRVHgY3XPpyyYFq8+RN2agiqRyAQw0+pQU=";
  };

  vendorHash = "sha256-65xkmL6eokQq36bh4tGsKxpV2B+Spojxc4B66f9FxGM=";

  nativeBuildInputs = lib.optional (stdenv.buildPlatform.canExecute stdenv.hostPlatform) installShellFiles;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $out/bin/wego --man > wego.1
    installManPage wego.1
  '';

  meta = {
    description = "Weather app for the terminal";
    homepage = "https://github.com/schachmat/wego";
    changelog = "https://github.com/schachmat/wego/releases/tag/${finalAttrs.version}";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ kordianbruck ];
    mainProgram = "wego";
  };
})
