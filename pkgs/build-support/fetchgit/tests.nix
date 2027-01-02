{
  lib,
  runCommand,
  testers,
  fetchgit,
  nix-prefetch-git,
  gitMinimal,
  jq,
  cacert,
  nix,
  closureInfo,
  ...
}:
let
  localRepoRevs = {
    sha1 = "4bc6989049dc83b5b655480434f3b5c37ee037e0";
    sha256 = "5eb1035777ee37d963eaed36b6089f5d66f9da53fe0c3b029384c75824c83cbc";
  };

  # Hermetic Git repositories for offline testing, one set per object format:
  #   <format>/super.git  branch `main`, tags `v1` and `v1-annotated`, submodule `sub` (`../sub.git`)
  #   <format>/sub.git
  # Commits are deterministic and working-tree contents are identical across object formats.
  localRepos =
    runCommand "fetchgit-test-repos"
      {
        nativeBuildInputs = [ gitMinimal ];
        env = {
          GIT_AUTHOR_NAME = "Nixpkgs";
          GIT_AUTHOR_EMAIL = "nixpkgs@localhost";
          GIT_AUTHOR_DATE = "2000-01-01T00:00:00Z";
          GIT_COMMITTER_NAME = "Nixpkgs";
          GIT_COMMITTER_EMAIL = "nixpkgs@localhost";
          GIT_COMMITTER_DATE = "2000-01-01T00:00:00Z";
          GIT_CONFIG_GLOBAL = "/dev/null";
          GIT_CONFIG_NOSYSTEM = "1";
        };
        expectedRevs = lib.mapAttrsToList (format: rev: "${format}=${rev}") localRepoRevs;
      }
      ''
        for format in sha1 sha256; do
          mkdir -p "$out/$format"

          git init --quiet --object-format="$format" --initial-branch=main sub
          echo "submodule" > sub/submodule-file
          git -C sub add submodule-file
          git -C sub commit --quiet -m "Initial commit"
          git clone --quiet --bare sub "$out/$format/sub.git"

          git init --quiet --object-format="$format" --initial-branch=main super
          echo "superproject" > super/file
          mkdir super/dir
          echo "subdirectory" > super/dir/file
          printf '[submodule "sub"]\n\tpath = sub\n\turl = ../sub.git\n' > super/.gitmodules
          git -C super add file dir/file .gitmodules
          git -C super update-index --add --cacheinfo "160000,$(git -C sub rev-parse HEAD),sub"
          git -C super commit --quiet -m "Initial commit"
          git -C super tag v1
          git -C super tag --annotate -m "Version 1" v1-annotated
          git clone --quiet --bare super "$out/$format/super.git"

          git -C super rev-parse HEAD > "$out/$format/rev"
          rm -rf sub super
        done

        for expectedRev in $expectedRevs; do
          format=''${expectedRev%%=*}
          if [[ "$(< "$out/$format/rev")" != "''${expectedRev#*=}" ]]; then
            echo "unexpected $format revision $(< "$out/$format/rev"), update \`localRepoRevs\` in tests.nix" >&2
            exit 1
          fi
        done
      '';

  localGitConfig = lib.toFile "gitconfig" (
    lib.generators.toGitINI {
      # Fetching submodules over the file transport is disabled by default.
      protocol.file.allow = "always";
      # Store-owned fixture repos may not be owned by the build user.
      safe.directory = "*";
    }
  );

  fetchLocal =
    format: args:
    testers.invalidateFetcherByDrvHash fetchgit (
      {
        url = "file://${localRepos}/${format}/super.git";
        gitConfigFile = localGitConfig;
        hash = "sha256-BSDzGy4pf5vLCJzI1Cp6qxKaR3F/93XiKbVVS5/HJJo=";
      }
      // args
    );
in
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

  sha1-rev = fetchLocal "sha1" {
    name = "sha1-rev-source";
    rev = localRepoRevs.sha1;
  };

  sha256-rev = fetchLocal "sha256" {
    name = "sha256-rev-source";
    rev = localRepoRevs.sha256;
  };

  sha256-tag = fetchLocal "sha256" {
    name = "sha256-tag-source";
    tag = "v1";
  };

  sha256-annotated-tag-in-rev = fetchLocal "sha256" {
    name = "sha256-annotated-tag-in-rev-source";
    rev = "v1-annotated";
  };

  sha256-branch = fetchLocal "sha256" {
    name = "sha256-branch-source";
    rev = "refs/heads/main";
  };

  sha256-deep = fetchLocal "sha256" {
    name = "sha256-deep-source";
    rev = localRepoRevs.sha256;
    deepClone = true;
    leaveDotGit = false;
  };

  # Git v3 defaults new repositories to SHA-256; ensure SHA-1 repos still fetch cleanly.
  sha1-rev-default-hash-sha256 = fetchLocal "sha1" {
    name = "sha1-rev-default-hash-sha256-source";
    rev = localRepoRevs.sha1;
    preFetch = "export GIT_DEFAULT_HASH=sha256";
  };

  sha1-tag-default-hash-sha256 = fetchLocal "sha1" {
    name = "sha1-tag-default-hash-sha256-source";
    tag = "v1";
    preFetch = "export GIT_DEFAULT_HASH=sha256";
  };

  sha256-object-format = fetchLocal "sha256" {
    name = "sha256-object-format-source";
    # An abbreviated SHA-256 commit hash of the same length as a SHA-1 commit hash.
    rev = lib.substring 0 40 localRepoRevs.sha256;
    objectFormat = "sha256";
  };

  prefetch-git-object-format =
    runCommand "nix-prefetch-git-object-format"
      {
        nativeBuildInputs = [
          nix-prefetch-git
          nix
          jq
        ];
        env.GIT_CONFIG_GLOBAL = localGitConfig;
        repos = localRepos;
      }
      ''
        export NIX_REMOTE="local?root=$(mktemp -d)"
        prefetch() { nix-prefetch-git --no-add-path --quiet --fetch-submodules "$@"; }

        # Output hash must depend on neither the repo's object format nor Git's default hash.
        for format in sha1 sha256; do
          expectedRev=$(< "$repos/$format/rev")
          for defaultHash in sha1 sha256; do
            for rev in "$expectedRev" refs/tags/v1 v1-annotated refs/heads/main HEAD; do
              GIT_DEFAULT_HASH=$defaultHash prefetch "file://$repos/$format/super.git" "$rev" > result.json
              jq -r .hash result.json >> hashes
              # Annotated tags resolve to the tag object rather than the commit; check OID length.
              fetchedRev=$(jq -r .rev result.json)
              if [[ "''${#fetchedRev}" != "''${#expectedRev}" ]]; then
                echo "unexpected revision $fetchedRev for $format repository (GIT_DEFAULT_HASH=$defaultHash, rev $rev)" >&2
                exit 1
              fi
            done
          done
        done
        if [[ "$(sort -u hashes | wc -l)" != 1 ]]; then
          echo "hashes differ:" >&2
          cat hashes >&2
          exit 1
        fi

        # Explicit --object-format overrides the 40-char fast path.
        abbrevSha256=$(cut -c1-40 "$repos/sha256/rev")
        prefetch --object-format sha256 "file://$repos/sha256/super.git" "$abbrevSha256" > result.json
        if [[ "$(jq -r .hash result.json)" != "$(head -n1 hashes)" ]]; then
          echo "unexpected hash with explicit --object-format sha256" >&2
          exit 1
        fi

        # Making `.git` deterministic is not supported for SHA-256 repositories.
        # On Git v3 (SHA-256 + reftable), the object-format guard fires first.
        status=0
        prefetch --leave-dotGit "file://$repos/sha256/super.git" refs/tags/v1 2> stderr || status=$?
        if [[ "$status" != 65 ]] || ! grep -F "cannot make a sha256-based Git repository deterministic" stderr; then
          echo "expected nix-prefetch-git --leave-dotGit to refuse a SHA-256 repository, got exit status $status" >&2
          cat stderr >&2
          exit 1
        fi
        # Pin the ref format to `files` so the SHA-1 `--leave-dotGit` sanity check
        # stays independent of Git v3's reftable default.
        GIT_DEFAULT_REF_FORMAT=files prefetch --leave-dotGit "file://$repos/sha1/super.git" refs/tags/v1 > /dev/null

        # Explicit --object-format is validated and not second-guessed.
        if prefetch --object-format "" "file://$repos/sha1/super.git" refs/tags/v1; then
          echo "expected nix-prefetch-git to reject empty --object-format" >&2
          exit 1
        fi
        if prefetch --object-format md5 "file://$repos/sha1/super.git" refs/tags/v1; then
          echo "expected nix-prefetch-git to reject --object-format md5" >&2
          exit 1
        fi
        if prefetch --object-format sha256 "file://$repos/sha1/super.git" refs/tags/v1; then
          echo "expected fetching a SHA-1 repository with --object-format sha256 to fail" >&2
          exit 1
        fi

        # Unreachable remotes fail cleanly during object format detection.
        status=0
        prefetch "file://$repos/does-not-exist.git" HEAD 2> stderr || status=$?
        if [[ "$status" == 0 ]] || ! grep -F "Unable to determine the object format of" stderr; then
          echo "expected unreachable remote to fail object format detection, got exit status $status" >&2
          cat stderr >&2
          exit 1
        fi

        # Origin-specific transport settings in GIT_CONFIG_GLOBAL (e.g. remote.origin.uploadpack)
        # must apply during remote object-format detection, not only during `git fetch`.
        uploadpackLog=$(mktemp)
        uploadpackWrapper=$(mktemp)
        cat > "$uploadpackWrapper" <<EOF
        #!/bin/sh
        echo called >> "$uploadpackLog"
        exec ${gitMinimal}/bin/git-upload-pack "\$@"
        EOF
        chmod +x "$uploadpackWrapper"
        originGitConfig=$(mktemp)
        cat "$GIT_CONFIG_GLOBAL" > "$originGitConfig"
        printf '\n[remote "origin"]\n\tuploadpack = %s\n' "$uploadpackWrapper" >> "$originGitConfig"
        GIT_CONFIG_GLOBAL="$originGitConfig" nix-prefetch-git --no-add-path --quiet "file://$repos/sha256/super.git" refs/tags/v1 > /dev/null
        if [[ "$(wc -l < "$uploadpackLog")" -lt 2 ]]; then
          echo "expected remote.origin.uploadpack to be used for both detection and fetch, got $(wc -l < "$uploadpackLog") call(s)" >&2
          exit 1
        fi

        # An enclosing Git checkout's `origin` must not hijack format detection when
        # TMPDIR lies inside an existing repository.
        enclosingRepo=$(mktemp -d)
        ${gitMinimal}/bin/git init --quiet --object-format=sha1 "$enclosingRepo"
        ${gitMinimal}/bin/git -C "$enclosingRepo" remote add origin "file://$repos/sha1/super.git"
        mkdir "$enclosingRepo/tmp"
        TMPDIR="$enclosingRepo/tmp" prefetch "file://$repos/sha256/super.git" refs/tags/v1 > result.json
        if [[ "$(jq -r .hash result.json)" != "$(head -n1 hashes)" ]]; then
          echo "unexpected hash when TMPDIR is inside an enclosing SHA-1 repository" >&2
          exit 1
        fi

        sort -u hashes > "$out"
      '';
}
