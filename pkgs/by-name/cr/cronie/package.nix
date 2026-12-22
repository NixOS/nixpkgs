{
  lib,
  autoreconfHook,
  fetchFromGitHub,
  stdenv,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cronie";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "cronie-crond";
    repo = "cronie";
    tag = "cronie-${finalAttrs.version}";
    hash = "sha256-1sTtPFJ1lCHai6MXZe3x6Yga6A7GaBuMoTgnNSQcOxk=";
  };

  configureFlags = [
    "--localstatedir=/var"
    "--sysconfdir=/etc"
  ];

  nativeBuildInputs = [ autoreconfHook ];

  outputs = [
    "out"
    "man"
  ];

  strictDeps = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  meta = {
    homepage = "https://github.com/cronie-crond/cronie";
    description = "Cron replacement, based on vixie-cron";
    changelog = "https://github.com/cronie-crond/cronie/blob/master/ChangeLog";
    license = with lib.licenses; [
      gpl2Plus
      isc
      lgpl21Plus
    ];
    mainProgram = "crond";
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.linux;
  };
})
