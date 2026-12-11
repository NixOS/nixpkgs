{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "openbao-plugin-secrets-oauthapp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.4.1";
=======
<<<<<<< HEAD
  version = "3.4.1";
=======
  version = "3.4.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.4.2";
=======
  version = "3.4.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "openbao";
    repo = "openbao-plugin-secrets-oauthapp";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-/ww6SpHxPWiChbiU1J7b8pd3pxSCUplj7ncju6Dg1ow=";
  };

  vendorHash = "sha256-NpB/ZlXDZ9TRKIK5m5o2QMrjduvR9n2CFc3DKndcNoU=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-qzlxsEtbUQNOqA7yBsPunTACtPVb0yu2mr9hlT6jxc4=";
  };

  vendorHash = "sha256-O/0kHlcMtBxk+QgVEW/WUGgfp0Vz3haOnoxSGH9fD0A=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-/ww6SpHxPWiChbiU1J7b8pd3pxSCUplj7ncju6Dg1ow=";
  };

  vendorHash = "sha256-NpB/ZlXDZ9TRKIK5m5o2QMrjduvR9n2CFc3DKndcNoU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "cmd/openbao-plugin-secrets-oauthapp" ];

  ldflags = [
    "-s"
  ];

  passthru = {
    pluginType = "secret";
    pluginName = "oauthapp";
    tests = { inherit (nixosTests) openbao; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "OpenBao secrets plugin for OAuth 2.0 supporting a variety of grant types";
    homepage = "https://github.com/openbao/openbao-plugin-secrets-oauthapp";
    changelog = "https://github.com/openbao/openbao-plugin-secrets-oauthapp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "openbao-plugin-secrets-oauthapp";
    maintainers = with lib.maintainers; [ kranzes ];
  };
})
