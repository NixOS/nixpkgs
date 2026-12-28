{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "kula";
  version = "0.23.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "c0m4r";
    repo = "kula";
    tag = finalAttrs.version;
    hash = "sha256-D79lgwY4hYMPBz2+KCnLF2yPILhbtvgJrZGWN+W/Xig=";
  };

  vendorHash = "sha256-gdOYNtBbCvDQBuVLo3f4QpagU3agVzdGm8D0pvkfl2c=";

  ldflags = [ "-s" ];

  subPackages = [
    "cmd/kula"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Real-time, self-contained Linux® monitoring tool";
    homepage = "https://github.com/c0m4r/kula";
    changelog = "https://github.com/c0m4r/kula/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ alinnow ];
    mainProgram = "kula";
    platforms = lib.platforms.linux;
  };
})
