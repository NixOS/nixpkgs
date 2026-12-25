{ fetchFromGitHub }:

{
  vkd3d-proton =
    let
      self = {
        pname = "vkd3d-proton";
        version = "3.2";

        src = fetchFromGitHub {
          owner = "HansKristian-Work";
          repo = "vkd3d-proton";
          tag = "v${self.version}";
          fetchSubmodules = true;
          #
          # Some files are filled by using Git commands; it requires deepClone.
          # More info at `checkout_ref` function in nix-prefetch-git.
          # However, `.git` is a bit nondeterministic (and Git itself makes no
          # guarantees whatsoever).
          # Place these Git commands inside postCheckout and don't leave `.git`.
          deepClone = true;
          fetchTags = true;
          leaveDotGit = false;
          postCheckout = ''
            pushd $out
            mkdir -p .nixpkgs-auxfiles/
            git describe --always --exclude='*' --abbrev=15 > .nixpkgs-auxfiles/vkd3d_build
            git describe --always --tags > .nixpkgs-auxfiles/vkd3d_version
            popd
          '';
          hash = "sha256-BxuvMuV2ol92Z2QxYVLYUDfZtndjshIlZrMKgvK8flw=";
        };
      };
    in
    self;
}
