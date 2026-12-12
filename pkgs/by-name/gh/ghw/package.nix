{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "ghw";
  version = "0.27.0";

  src = fetchFromGitHub {
    owner = "jaypipes";
    repo = "ghw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zGlXYiH7aKz8ECCMejuEGaByVesX3UK0zKBXSUkN9sk=";
  };

  proxyVendor = true;
  vendorHash = "sha256-N8AUTt4GXphxr3NHUZpS1sf6CVHH1UXADJbwwS736oc=";

  subPackages = [ "cmd/ghwc" ];
  doCheck = false; # wants to read from /sys and other places not allowed

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Go HardWare discovery/inspection library";
    mainProgram = "ghwc";
    homepage = "https://github.com/jaypipes/ghw";
    maintainers = [ lib.maintainers.mmlb ];
    license = lib.licenses.asl20;
  };
})
