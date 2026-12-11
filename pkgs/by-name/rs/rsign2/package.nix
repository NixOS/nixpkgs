{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rsign2";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.6.7";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-wqIckE3yG99kaycpwYSEIH2m/reZMfoDKN26jDTH3u4=";
  };

  cargoHash = "sha256-llZiklXfBrBLnB3Y+HDiAi1g7QzARaeun/q/wPAwLp4=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.7.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-V7pe4LaitTfQhdBW7OZxK3IRtsc/H2q4DR3yhQLKd+0=";
  };

  cargoHash = "sha256-CYbWYjzdg87IoaH1HSC7xMgT6UkREa4jdfDzht7KG+k=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.6.7";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-wqIckE3yG99kaycpwYSEIH2m/reZMfoDKN26jDTH3u4=";
  };

  cargoHash = "sha256-llZiklXfBrBLnB3Y+HDiAi1g7QzARaeun/q/wPAwLp4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "Command-line tool to sign files and verify signatures";
    homepage = "https://github.com/jedisct1/rsign2";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "rsign";
  };
})
