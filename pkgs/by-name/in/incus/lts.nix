import ./generic.nix {
  hash = "sha256-yS2dsZr4MUJDE1/sW5e2WVdxDu55mwvFwMSTFZ7HBXM=";
  version = "7.0.2-unstable-2026-12-18";
  vendorHash = "sha256-heDfTOP0j3jXpwwwPSSrunf/OGugnco/QsTKyx4clkI=";
  rev = "def23172ae126a525550ced91c16c798d16e72ce";
  lts = true;
  nixUpdateExtraArgs = [
    "--version-regex=^v(7\\.0\\.[0-9]+)$"
    "--override-filename=pkgs/by-name/in/incus/lts.nix"
  ];
}
