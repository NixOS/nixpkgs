{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "linktui";
  version = "2";

  src = fetchFromGitHub {
    owner = "stinmark";
    repo = "linktui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uLZWuMT8RvXxu7lAVRYZYexRI5mRRzAlB7fPmOaWzYg=";
  };

  vendorHash = "sha256-pwDTclvZJ0K5EcK/jhYsuMIktgwSn9WHHOl/ptDVPUc=";

  __structuredAttrs = true;

  meta = {
    description = "TUI based Wi-Fi, Bluetooth and VPN manager for Linux";
    homepage = "https://github.com/stinmark/linktui";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ stinmark ];
    mainProgram = "linktui";
    platforms = lib.platforms.linux;
  };
})
