{
  fetchDolphinSrc,
  fetchpatch,
  stdenv,
  lib,
}:
finalAttrs: {
  pname = "dolphin-emu-primehack";
  version = "1.0.9";

  updateScriptArgs = [
    "--version-regex"
    "^(1\\.[0-9]+\\.[0-9]+[a-z]?)$"
  ];

  src = fetchDolphinSrc {
    owner = "shiiion";
    repo = "dolphin";
    tag = finalAttrs.version;
    hash = "sha256-SLTsDHDhBa1d5XOxQRNKBiBpIIntir9D4rhQtQz4w44=";
  };

  patches = [
    (fetchpatch {
      name = "fmt12.patch"; # https://github.com/dolphin-emu/dolphin/pull/14694
      url = "https://github.com/dolphin-emu/dolphin/commit/8328469f5e48ba455d97ad15ebb9289170a662aa.patch";
      hash = "sha256-Ua5UVOczVtovhJ2g9UdSq93jXEeP968wlaXBWaYwi/s=";
    })

    # Rename everything that would collide with dolphin-emu
    ./primehack-rename-files.patch
  ];

  extraPostPatch = ''
    # the NSView type from AppKit is not being found
    substituteInPlace Source/Core/InputCommon/ControllerInterface/Quartz/QuartzKeyboardAndMouse.h --replace-fail \
      '#include <QuartzCore/QuartzCore.h>' \
      $'#include <QuartzCore/QuartzCore.h>\n#include <AppKit/AppKit.h>'
  '';

  darwinAppName = "PrimeHack";

  versionTestAttrs = {
    command = "dolphin-emu-primehack-nogui --version";
    version = "PrimeHack";
  };

  meta = {
    homepage = "https://github.com/shiiion/dolphin";
    changelog = "https://github.com/shiiion/dolphin/releases/tag/${finalAttrs.version}";
    description = "Dolphin fork with Metroid Prime Trilogy mouse and keyboard controls";
    mainProgram = if stdenv.hostPlatform.isDarwin then "PrimeHack" else "dolphin-emu-primehack";
    maintainers = with lib.maintainers; [ mistyttm ];
  };
}
