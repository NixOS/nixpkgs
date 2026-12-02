{
  lib,
  rustPlatform,
  fetchFromGitHub,
  stdenv,
  pkg-config,
  libgit2,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-graph";
  version = "0.9.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "git-bahn";
    repo = "git-graph";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6p3hPOAqGDufDHG9oi2BdxtqB/g5ecl9gpZxAY6bTV8=";
  };

  cargoHash = "sha256-bR5urq8sLBqH6NekQmk3qCAGHl8IrSdv1NaFX1bkizk=";

  env.LIBGIT2_NO_VENDOR = 1;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libgit2 ];

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  meta = {
    description = "Command line tool to show clear git graphs arranged for your branching model";
    homepage = "https://github.com/git-bahn/git-graph";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      cafkafk
      matthiasbeyer
    ];
    mainProgram = "git-graph";
  };
})
