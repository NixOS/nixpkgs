{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "routedns";
  version = "1.1.12";

  src = fetchFromGitHub {
    owner = "folbricht";
    repo = "routedns";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Prl94sWLC9sUKwTKfHy8Etb3HF0EMmRPzNcRGne9USo=";
  };

  vendorHash = "sha256-kIYvXX8B8HngKNGGoyHmO1lTbtT0YAUitF6DDGn6QL4=";

  subPackages = [ "./cmd/routedns" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/folbricht/routedns.BuildVersion=v${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/folbricht/routedns";
    description = "DNS stub resolver, proxy and router";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ jsimonetti ];
    mainProgram = "routedns";
  };
})
