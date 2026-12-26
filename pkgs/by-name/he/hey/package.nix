{
  buildGoModule,
  lib,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "hey";
  version = "0.1.5";

  src = fetchFromGitHub {
    owner = "rakyll";
    repo = "hey";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fF3N/jDzpMFu6kXuHFDNaIjhFWJQWZAmZp5UTtMUmoU=";
  };

  vendorHash = "sha256-7lDArYNtCezHFijx1nr8+cF+10rLj67KuqjzdfCKXJ4=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "HTTP load generator, ApacheBench (ab) replacement";
    homepage = "https://github.com/rakyll/hey";
    changelog = "https://github.com/rakyll/hey/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ alex-bartleynees ];
    mainProgram = "hey";
  };
})
