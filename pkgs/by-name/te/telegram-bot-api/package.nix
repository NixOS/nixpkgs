{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gperf,
  openssl,
  zlib,
  versionCheckHook,
}:

stdenv.mkDerivation {
  pname = "telegram-bot-api";
  version = "10.5";

  src = fetchFromGitHub {
    owner = "tdlib";
    repo = "telegram-bot-api";
    # https://github.com/tdlib/telegram-bot-api/issues/783
    rev = "5df614c91dab8662cfbb24a501ec89949fdcfebb";
    hash = "sha256-QdqUCKBT6BuE2ssMvi58NcMb+m1uzsiGGHynsKDY3wE=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    gperf
  ];

  buildInputs = [
    openssl
    zlib
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  meta = {
    description = "Telegram Bot API server";
    homepage = "https://github.com/tdlib/telegram-bot-api";
    license = lib.licenses.boost;
    maintainers = with lib.maintainers; [
      Anillc
      Forden
      nartsiss
    ];
    platforms = lib.platforms.all;
    mainProgram = "telegram-bot-api";
  };
}
