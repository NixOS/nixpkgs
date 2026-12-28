{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zpaqfranz";
  version = "66.1";

  src = fetchFromGitHub {
    owner = "fcorbelli";
    repo = "zpaqfranz";
    tag = finalAttrs.version;
    hash = "sha256-fD4xECiJokB6cP9gcooV8sC2vBpsd3kjyomrOtaUcww=";
  };

  nativeBuildInputs = [
    installShellFiles
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  postInstall = ''
    # The "dir" alias collides with coreutils.
    rm $out/bin/dir
    installManPage man/zpaqfranz.1
  '';

  meta = {
    homepage = "https://github.com/fcorbelli/zpaqfranz";
    changelog = "https://github.com/fcorbelli/zpaqfranz/releases/tag/${finalAttrs.version}";
    description = "Advanced multiversioned deduplicating archiver, with HW acceleration, encryption and paranoid-level tests";
    mainProgram = "zpaqfranz";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.unix;
  };
})
