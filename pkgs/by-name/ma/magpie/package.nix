{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "magpie";
  version = "0.1.7428";

  src = fetchFromGitHub {
    owner = "yetone";
    repo = "magpie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WVO/HSvoa/jFCFW+0YKnmDGJ0XC5acRlE0NvTUubZO8=";
  };

  vendorHash = "sha256-6kV+AUDffxwFeFB21k4q/THCysuGWQWnT0BYrMh7R0M=";
  __structuredAttrs = true;

  subPackages = [ "." ];
  tags = [
    "nogui"
    "grpcnotrace"
  ];
  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.version=${finalAttrs.version}"
  ];

  # The upstream suite needs network access and is not needed to build the
  # terminal-only binary.
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "One local gateway and model picker for every AI agent";
    homepage = "https://github.com/yetone/magpie";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
    platforms = lib.platforms.unix;
    mainProgram = "magpie";
  };
})
