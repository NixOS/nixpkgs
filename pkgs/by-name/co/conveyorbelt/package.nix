{
  bash,
  coreutils,
  dbus,
  fetchFromGitHub,
  lib,
  nix-update-script,
  nushell,
  rustPlatform,
  ungoogled-chromium,
  westonLite,
  writableTmpDirAsHomeHook,
  pkg-config,
  libgit2,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "conveyorbelt";
  version = "0.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "molybdenumsoftware";
    repo = "conveyorbelt";
    rev = "443bf88198096eda6753dc55cb559e1c9687f3d1";
    hash = "sha256-NLgsyNm0w3MqE5JNRiZP2WCxYjzyUuZQ/wCEfmh4jXw=";
  };

  cargoHash = "sha256-/+v5wSjp5vuz8RmUMhw6G2qmxkxtAs3Nl9rEYe76Is8=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libgit2 ];
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  # these are all for tests and they don't end up in the runtime closure
  env = {
    CHROMIUM_BIN_PATH = "${ungoogled-chromium}/bin";
    DBUS_DAEMON_EXE = lib.getExe' dbus "dbus-daemon";
    DBUS_SESSION_CONFIG_FILE = "${dbus}/share/dbus-1/session.conf";
    LN_EXE = lib.getExe' coreutils "ln";
    NU_EXE = lib.getExe nushell;
    UNLINK_EXE = lib.getExe' coreutils "unlink";
    WESTON_EXE = lib.getExe westonLite;
    _BASH_EXE = lib.getExe bash;
  };

  dontStrip = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Web dev workflow; stack-agnostic, hand-coded 🦀";
    homepage = "https://github.com/molybdenumsoftware/conveyorbelt";
    license = lib.licenses.mit;
    mainProgram = "conveyorbelt";
    maintainers = with lib.maintainers; [
      brainrape
      mightyiam
      shivaraj-bh
    ];
  };
})
