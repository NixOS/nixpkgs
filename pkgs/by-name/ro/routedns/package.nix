{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "routedns";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.4";
=======
<<<<<<< HEAD
  version = "1.0.4";
=======
  version = "1.0.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.8";
=======
  version = "1.0.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "folbricht";
    repo = "routedns";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-Mx7qbGp1K7ErStlivD+/24qU7QLNk52QJdmQvUQo7Gw=";
  };

  vendorHash = "sha256-8yMzPHU/Xmx+fVmTTFx+A70UT9KnfOUYUMIZ570Elyg=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-PWfbSZxmuMh/GHbbvJWzLNfGuhbsvY6QtMbjqMs0dIc=";
  };

  vendorHash = "sha256-9PDztN2uXQ8rPC8dEAk5CWirdlvhxi6wzr0dE6mtEcc=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-Mx7qbGp1K7ErStlivD+/24qU7QLNk52QJdmQvUQo7Gw=";
  };

  vendorHash = "sha256-8yMzPHU/Xmx+fVmTTFx+A70UT9KnfOUYUMIZ570Elyg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
