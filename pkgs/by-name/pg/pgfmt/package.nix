{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "pgfmt";
  version = "2.3.7";

  src = fetchFromGitHub {
    owner = "gmr";
    repo = "pgfmt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-f386BPZoZnCcKnBEd0H+hxKBYGe1Nyje5rsShEDzqJ8=";
  };

  cargoHash = "sha256-5gqTJSgeixG9j3W9e1bMggurKuhMdk8j3HwjXvP2S+M=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    changelog = "https://github.com/gmr/pgfmt/releases/tag/${finalAttrs.src.tag}";
    description = "PostgreSQL SQL formatter";
    homepage = "https://github.com/gmr/pgfmt";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.amaidurova ];
    mainProgram = "pgfmt";
  };
})
