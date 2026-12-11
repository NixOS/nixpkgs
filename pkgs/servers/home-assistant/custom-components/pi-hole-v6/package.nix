{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  nix-update-script,
}:

buildHomeAssistantComponent rec {
  owner = "bastgau";
  domain = "pi_hole_v6";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.23.0";
=======
<<<<<<< HEAD
  version = "1.23.0";
=======
  version = "1.24.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.24.0";
=======
  version = "1.23.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    inherit owner;
    repo = "ha-pi-hole-v6";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-MLykZvrggKPwApc/uZgfNmv004lRLPsFucjgHH/zFq4=";
=======
<<<<<<< HEAD
    hash = "sha256-MLykZvrggKPwApc/uZgfNmv004lRLPsFucjgHH/zFq4=";
=======
    hash = "sha256-xB6DXXDaf1kPpPfAAq395zMAskj+4/IEKGnuH63MFLc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-xB6DXXDaf1kPpPfAAq395zMAskj+4/IEKGnuH63MFLc=";
=======
    hash = "sha256-MLykZvrggKPwApc/uZgfNmv004lRLPsFucjgHH/zFq4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # has no tests
  doCheck = false;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=^v([0-9]+\\.[0-9]+\\.[0-9]+)$" ];
  };

  meta = {
    changelog = "https://github.com/bastgau/ha-pi-hole-v6/releases/tag/${src.tag}";
    description = "Pi-hole V6 Integration for Home Assistant";
    longDescription = ''
      This custom integration restored compatibility between Home Assistant and Pi-hole, which was no longer supported by the native integration.
      Today, this integration offers additional and complementary features.
    '';
    homepage = "https://github.com/bastgau/ha-pi-hole-v6";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
}
