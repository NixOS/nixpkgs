{
  lib,
  runCommand,
  testers,
  fetchgit,
  nix-prefetch-git,
  jq,
  cacert,
  nix,
  closureInfo,
  ...
}:
{
  simple = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    sha256 = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
  };

  collect-rev = testers.invalidateFetcherByDrvHash fetchgit {
    name = "collect-rev-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    hash = "sha256-AUTX1K7J5+fojvKYJacXYVV5kio3hrWYz5MCekO6h68=";
    postCheckout = ''
      git -C "$out" rev-parse HEAD | tee "$out/revision.txt"
    '';
  };

  simple-tag = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
  };

  describe-tag = testers.invalidateFetcherByDrvHash fetchgit {
    name = "describe-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    hash = "sha256-y7l+46lVP2pzJwGON5qEV0EoxWofRoWAym5q9VXvpc8=";
    postCheckout = ''
      { git -C "$out" describe || echo "git describe failed"; } | tee "$out"/describe-output.txt
    '';
  };

  describe-tag-from-rev = testers.invalidateFetcherByDrvHash fetchgit {
    name = "describe-tag-from-rev-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "23568ee4493aca1beac0c61dd83536d0a53f3012";
    fetchTags = true;
    leaveDotGit = false;
    hash = "sha256-y7l+46lVP2pzJwGON5qEV0EoxWofRoWAym5q9VXvpc8="; # Should be identical to describe-tag
    postCheckout = ''
      { git -C "$out" describe || echo "git describe failed"; } | tee "$out"/describe-output.txt
    '';
  };

  simple-deep = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-deep-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    deepClone = true;
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
    postFetch = ''
      rm -r $out/.git
    '';
  };

  simple-deep-nogit = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-deep-nogit-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    deepClone = true;
    leaveDotGit = false;
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
  };

  parent-rev = testers.invalidateFetcherByDrvHash fetchgit {
    name = "parent-rev-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    deepClone = true;
    postFetch = ''
      { git -C "$out" rev-parse HEAD~1 || echo "git rev-parse HEAD~1 failed"; } | tee "$out"/parent_commit.txt
      rm -r $out/.git
    '';
    hash = "sha256-HG33g/bst24lBkm2VPtO0y3OloCU/4N60Ufi5DISjD4=";
  };

  parent-rev-nogit = testers.invalidateFetcherByDrvHash fetchgit {
    name = "parent-rev-nogit-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    deepClone = true;
    leaveDotGit = false;
    postCheckout = ''
      { git -C "$out" rev-parse HEAD~1 || echo "git rev-parse HEAD~1 failed"; } | tee "$out"/parent_commit.txt
    '';
    hash = "sha256-HG33g/bst24lBkm2VPtO0y3OloCU/4N60Ufi5DISjD4=";
  };

  simple-deep-tag = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    deepClone = true;
    postFetch = ''
      rm -r "$out"/.git
    '';
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
  };

  simple-deep-tag-nogit = testers.invalidateFetcherByDrvHash fetchgit {
    name = "simple-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    deepClone = true;
    leaveDotGit = false;
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
  };

  deep-describe-tag = testers.invalidateFetcherByDrvHash fetchgit {
    name = "describe-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    deepClone = true;
    leaveDotGit = false;
    postCheckout = ''
      { git -C "$out" describe || echo "git describe failed"; } | tee "$out"/describe-output.txt
    '';
    hash = "sha256-y7l+46lVP2pzJwGON5qEV0EoxWofRoWAym5q9VXvpc8=";
  };

  describe-tag-and-parent-rev = testers.invalidateFetcherByDrvHash fetchgit {
    name = "describe-tag-and-parent-rev-nix-source";
    url = "https://github.com/NixOS/nix";
    tag = "2.3.15";
    deepClone = true;
    leaveDotGit = false;
    postCheckout = ''
      { git -C "$out" describe || echo "git describe failed"; } | tee "$out"/describe-output.txt
      { git -C "$out" rev-parse HEAD~1 || echo "git rev-parse HEAD~1 failed"; } | tee "$out"/parent_commit.txt
    '';
    hash = "sha256-tPxc4mPweoS4PjBKj6PAGFsAAnQ52KXVSrnQl5cC7k0=";
  };

  describe-tag-unstable-version = testers.invalidateFetcherByDrvHash fetchgit {
    name = "describe-tag-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    # for `git describe`
    tag = "2.3.15";
    hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
    postCheckout = ''
      { git -C "$out" describe || echo "git describe failed"; } | tee describe-output.txt
    '';
  };

  sparseCheckout = testers.invalidateFetcherByDrvHash fetchgit {
    name = "sparse-checkout-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    sparseCheckout = [
      "src"
      "tests"
    ];
    sha256 = "sha256-g1PHGTWgAcd/+sXHo1o6AjVWCvC6HiocOfMbMh873LQ=";
  };

  sparseCheckoutNonConeMode = testers.invalidateFetcherByDrvHash fetchgit {
    name = "sparse-checkout-non-cone-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    sparseCheckout = [
      "src"
      "tests"
    ];
    nonConeMode = true;
    sha256 = "sha256-FknO6C/PSnMPfhUqObD4vsW4PhkwdmPa9blNzcNvJQ4=";
  };

  leave-git = testers.invalidateFetcherByDrvHash fetchgit {
    name = "leave-git-nix-source";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    sha256 = "sha256-VmQ38+lr+rNPaTnjjV41uC2XSN4fkfZAfytE2uKyLfo=";
    leaveDotGit = true;
  };

  submodule-simple = testers.invalidateFetcherByDrvHash fetchgit {
    name = "submodule-simple-source";
    url = "https://github.com/pineapplehunter/nix-test-repo-with-submodule";
    rev = "26473335b84ead88ee0a3b649b1c7fa4a91cfd4a";
    sha256 = "sha256-rmP8PQT0wJBopdtr/hsB7Y/L1G+ZPdHC2r9LB05Qrj4=";
    fetchSubmodules = true;
  };

  submodule-leave-git = testers.invalidateFetcherByDrvHash fetchgit {
    name = "submodule-leave-git-source";
    url = "https://github.com/pineapplehunter/nix-test-repo-with-submodule";
    rev = "26473335b84ead88ee0a3b649b1c7fa4a91cfd4a";
    sha256 = "sha256-EC2PMEEtA7f5OFdsluHn7pi4QXhCZuFML8tib4pV7Ek=";
    leaveDotGit = true;
    fetchSubmodules = true;
  };

  submodule-deep = testers.invalidateFetcherByDrvHash fetchgit {
    name = "submodule-deep-source";
    url = "https://github.com/pineapplehunter/nix-test-repo-with-submodule";
    rev = "26473335b84ead88ee0a3b649b1c7fa4a91cfd4a";
    sha256 = "sha256-3zWogs6EZBnzUfz6gBnigETTKGYl9KFKFgsy6Bl4DME=";
    deepClone = true;
    fetchSubmodules = true;
    # deepClone implies leaveDotGit, so delete the .git directory after
    # fetching to distinguish from the submodule-leave-git-deep test.
    postFetch = "rm -r $out/.git";
  };

  submodule-revision-count = testers.invalidateFetcherByDrvHash fetchgit {
    name = "submodule-revision-count-source";
    url = "https://github.com/pineapplehunter/nix-test-repo-with-submodule";
    rev = "26473335b84ead88ee0a3b649b1c7fa4a91cfd4a";
    hash = "sha256-ok1e6Pb0fII5TF8HXF8DXaRGSoq7kgRCoXqSEauh1wk=";
    fetchSubmodules = true;
    deepClone = true;
    leaveDotGit = false;
    postCheckout = ''
      { git -C "$out" rev-list --count HEAD || echo "git rev-list failed"; } | tee "$out/revision_count.txt"
      { git -C "$out/nix-test-repo-submodule" rev-list --count HEAD || echo "git rev-list failed"; } | tee "$out/nix-test-repo-submodule/revision_count.txt"
    '';
  };

  submodule-leave-git-deep = testers.invalidateFetcherByDrvHash fetchgit {
    name = "submodule-leave-git-deep-source";
    url = "https://github.com/pineapplehunter/nix-test-repo-with-submodule";
    rev = "26473335b84ead88ee0a3b649b1c7fa4a91cfd4a";
    sha256 = "sha256-ieYn9I/0RgeSwQkSqwKaU3RgjKFlRqMg7zw0Nvu3azA=";
    deepClone = true;
    leaveDotGit = true;
    fetchSubmodules = true;
  };

  # 26 November 2026: GitHub only supports the "smart" Git HTTP protocol, so
  # isn't a suitable target for this test[0].  Further, I (@me-and) haven't
  # been able to find any server that *only* supports the "dumb" protocol,
  # which means testing the "dumb" protocol still works requires setting
  # environment variables to prevent the "smart" protocol being used.  That
  # means we're still testing that the "dumb" protocol works, but we're not
  # testing automatic fallback to the "dumb" protocol for servers that don't
  # support the "smart" protocol.
  #
  # [0]: https://github.blog/news-insights/the-library/git-dumb-http-transport-to-be-turned-off-in-90-days/
  #
  # To test automatic fallback, I believe we'd need to do one of the following:
  #
  # - Find a server that's both sufficiently reliable to be used for Nixpkgs
  #   tests, and that doesn't support the "smart" protocol at all.  In this
  #   circumstance, I expect we'd also want to add a check that the server
  #   doesn't get updated to add "smart" support in future, so we make sure the
  #   test doesn't silently switch to using the "smart" protocol after all.
  # - Swap this test for one that spins up a pair of VMs or containers.  One
  #   would run a Git server that is configured to only support the "dumb"
  #   protocol, and the other would perform the fetchgit operation.
  dumb-http-signed-tag = testers.invalidateFetcherByDrvHash fetchgit {
    name = "dumb-http-signed-tag-source";
    url = "https://git.scottworley.com/pub/git/pinch";
    rev = "v3.0.14";
    preFetch = "export GIT_SMART_HTTP=0";
    sha256 = "sha256-bd0Lx75Gd1pcBJtwz5WGki7XoYSpqhinCT3a77wpY2c=";
  };

  fetchTags = testers.invalidateFetcherByDrvHash fetchgit {
    name = "fetchgit-fetch-tags-test";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    fetchTags = true;
    leaveDotGit = true;
    sha256 = "sha256-y7l+46lVP2pzJwGON5qEV0EoxWofRoWAym5q9VXvpc8=";
    postFetch = ''
      cd $out && git describe --tags --always > describe-output.txt 2>&1 || echo "git describe failed" > describe-output.txt
      # See https://github.com/NixOS/nixpkgs/issues/412967#issuecomment-2927452118
      rm -rf .git
    '';
  };

  rootDir = testers.invalidateFetcherByDrvHash fetchgit {
    name = "fetchgit-with-rootdir";
    url = "https://github.com/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    rootDir = "misc/systemd";
    sha256 = "sha256-UhxHk4SrXYq7ZDMtXLig5SigpbITrVgkpFTmryuvpcM=";
  };

  # Make sure that if an expected hash is given and the corresponding store path exists already, no fetch is done
  cached-prefetch-avoids-fetch =
    let
      name = "cached-prefetch-avoids-fetch";
      url = "https://github.com/NixOS/nix";
      rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
      sha256 = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
      fetched = fetchgit {
        inherit
          name
          url
          rev
          sha256
          ;
      };
    in
    runCommand "cached-prefetch-avoids-fetch"
      {
        nativeBuildInputs = [
          nix-prefetch-git
          nix
        ];
      }
      ''
        export NIX_REMOTE=local?root=$(mktemp -d)
        nix-store --load-db < ${closureInfo { rootPaths = fetched; }}/registration
        nix-prefetch-git --name "${name}" "${url}" "${rev}" "${sha256}" > $out
      '';

  prefetch-git-no-add-path =
    testers.invalidateFetcherByDrvHash
      (
        {
          name,
          url,
          rev,
          hash,
          ...
        }:
        runCommand name
          {
            buildInputs = [
              nix-prefetch-git
              nix
              cacert
              jq
            ];
            outputHashMode = "recursive";
            outputHashAlgo = null;
            outputHash = hash;
            inherit url rev;
          }
          ''
            store_root="$(mktemp -d)"
            prefetch() { NIX_REMOTE="local?root=$store_root" nix-prefetch-git $@ "$url" --rev "$rev" | jq -r .path; }
            path="$(prefetch --no-add-path)"
            if test -e "$store_root/$path"; then
              echo "$path exists in $NIX_REMOTE when it shouldn't" >&2
              exit 1
            fi
            path_added="$(prefetch)"
            if ! test -e "$store_root/$path"; then
              echo "$path_added doesn't exist in NIX_REMOTE when it should" >&2
              exit 1
            fi
            if test "$path" != "$path_added"; then
              echo "Paths are different with and without --no-add-path: $path != $path_added" >&2
              exit 1
            fi
            cp -r "$store_root/$path_added" "$out"
          ''
      )
      {
        name = "nix-prefetch-git-no-add-path";
        url = "https://github.com/NixOS/nix";
        rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
        hash = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
      };

  withGitConfig = testers.invalidateFetcherByDrvHash fetchgit {
    name = "fetchgit-with-config";
    url = "https://doesntexist.forsure/NixOS/nix";
    rev = "9d9dbe6ed05854e03811c361a3380e09183f4f4a";
    sha256 = "sha256-7DszvbCNTjpzGRmpIVAWXk20P0/XTrWZ79KSOGLrUWY=";
    gitConfigFile = lib.toFile "gitconfig" (
      lib.generators.toGitINI {
        url."https://github.com".insteadOf = "https://doesntexist.forsure";
      }
    );
  };
}
