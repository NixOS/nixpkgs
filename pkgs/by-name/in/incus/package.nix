import ./generic.nix {
  hash = "sha256-f/b8AGR2wfrWcRaNA+RGnDttv6en/DWU8tfRoXnBM/E=";
  version = "7.8.0";
  vendorHash = "sha256-ve3wnroS8Q7b1I9GFfyYfswFIPTvlc1jhyabgU7VXpo=";
  nixUpdateExtraArgs = [
    "--override-filename=pkgs/by-name/in/incus/package.nix"
  ];
}
