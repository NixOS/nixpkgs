{
  fetchDolphinSrc,
  lib,
  xvfb-run,
  stdenv,
}:
finalAttrs: {
  pname = "dolphin-emu";
  version = "2609b"; # Please backport to stable for netplay compat
  updateScriptArgs = [
    "--version-regex"
    "^([0-9]{4}[a-z]*)$"
  ];

  src = fetchDolphinSrc {
    owner = "dolphin-emu";
    repo = "dolphin";
    tag = finalAttrs.version;
    hash = "sha256-7e9wjc0+B25qDKzILz18z0cMMdUczRUDvsh8mKLAM2c=";
  };

  darwinAppName = "Dolphin";

  versionTestAttrs = {
    command = "${lib.getExe xvfb-run} dolphin-emu --version";
    version = finalAttrs.version;
  };

  meta = {
    homepage = "https://dolphin-emu.org";
    description = "Gamecube/Wii/Triforce emulator for x86_64 and ARMv8";
    mainProgram = if stdenv.hostPlatform.isDarwin then "Dolphin" else "dolphin-emu";
    branch = "master";
    maintainers = with lib.maintainers; [ pbsds ];
  };
}
