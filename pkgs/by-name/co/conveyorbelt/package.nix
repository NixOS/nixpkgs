{
  bash,
  brave,
  coreutils,
  dbus,
  fetchFromGitHub,
  lib,
  libgit2,
  makeFontsConf,
  nix-update-script,
  nushell,
  pkg-config,
  rustPlatform,
  stdenv,
  westonLite,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "conveyorbelt";
  version = "1.2.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "molybdenumsoftware";
    repo = "conveyorbelt";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Xt4/j0T9Xbmmiiamx+DO0TLm3LidXGBuXZmnRXfmToQ=";
  };

  cargoHash = "sha256-dc9cCJIruPJEUdvYzopyQuqWCPUb00fa7gRj8f/0CUg=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libgit2 ];
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  # these are all for tests and they don't end up in the runtime closure
  env = {
    # seems to be the only chromium available for darwin
    CHROMIUM_EXE = lib.getExe brave;
    LN_EXE = lib.getExe' coreutils "ln";
    NU_EXE = lib.getExe nushell;
    UNLINK_EXE = lib.getExe' coreutils "unlink";
    _BASH_EXE = lib.getExe bash;
    _FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ ]; };
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    DBUS_DAEMON_EXE = lib.getExe' dbus "dbus-daemon";
    DBUS_SESSION_CONFIG_FILE = "${dbus}/share/dbus-1/session.conf";
    WESTON_EXE = lib.getExe westonLite;
  };

  # upstream checks on darwin pass, but only outside the nix sandbox
  doCheck = !stdenv.hostPlatform.isDarwin;

  dontStrip = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Static server & watch➜exec➜reloader for web dev; stack-agnostic; hand coded 🦀";
    homepage = "https://github.com/molybdenumsoftware/conveyorbelt";
    license = lib.licenses.mit;
    mainProgram = "conveyorbelt";
    maintainers = with lib.maintainers; [
      brainrape
      mightyiam
      shivaraj-bh
    ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
