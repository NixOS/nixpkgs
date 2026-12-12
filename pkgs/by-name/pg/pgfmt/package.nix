{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "pgfmt";
  version = "2.3.6";

  src = fetchFromGitHub {
    owner = "gmr";
    repo = "pgfmt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-016deol54hFgtDu/Bk9rLPX8WXgaJObqfwmL19iEIJQ=";
  };

  cargoHash = "sha256-rQPBsdv74ZO8WCXb1fxhIqMB6RDlZRWOQ4Vh1V+p+Qk=";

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
