{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "yo";
  version = "8.1.0";

  src = fetchFromGitHub {
    owner = "yeoman";
    repo = "yo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TfAd+8Qfz3EIqb/HDQNlKtN9wXmeNwxuGca0zHD1mRE=";
  };

  npmDepsHash = "sha256-u9BcK+/hSs0w8sSnlA3jJq8hLiplUeQARS7M7gTvDt4=";

  dontNpmBuild = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool for running Yeoman generators";
    homepage = "https://github.com/yeoman/yo";
    license = lib.licenses.bsd2;
    mainProgram = "yo";
    maintainers = with lib.maintainers; [ chillcicada ];
  };
})
