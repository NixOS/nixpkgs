{
  nixpkgs,
  officialRelease,
  pkgs ? import nixpkgs.outPath { },
  nix ? pkgs.nix,
  lib-tests ? import ../../lib/tests/release.nix { inherit pkgs; },
}:

pkgs.releaseTools.sourceTarball {
  name = "nixpkgs-tarball";
  src = nixpkgs;

  inherit officialRelease;
  version = pkgs.lib.fileContents ../../.version;
  versionSuffix = "pre${
    if nixpkgs ? lastModified then
      builtins.substring 0 8 (nixpkgs.lastModifiedDate or nixpkgs.lastModified)
    else
      toString (nixpkgs.revCount or 0)
  }.${nixpkgs.shortRev or "dirty"}";

  buildInputs = with pkgs; [
    nix.out
    jq
    lib-tests
    brotli
    zstd
  ];

  configurePhase = ''
    eval "$preConfigure"
    releaseName=nixpkgs-$VERSION$VERSION_SUFFIX
    echo -n $VERSION_SUFFIX > .version-suffix
    echo -n ${nixpkgs.rev or nixpkgs.shortRev or "dirty"} > .git-revision
    echo "release name is $releaseName"
    echo "git-revision is $(cat .git-revision)"
  '';

  dontUnpack = true;

  dontBuild = false;

  doCheck = true;

  checkPhase = ''
    echo "generating packages.json"

    NIX_STATE_DIR=$TMPDIR NIX_PATH= nix-instantiate --eval --raw --expr "import $src/pkgs/top-level/packages-info.nix {}" | sed "s|$src/||g" | jq -c > packages.json

    # Arbitrary number. The index has ~115k packages as of April 2024.
    if [ $(jq -r '.packages | length' < packages.json) -lt 100000 ]; then
      echo "ERROR: not enough packages in the search index, bailing out!"
      exit 1
    fi

    packages=$out/packages.json.br

    mkdir -p $out/nix-support
    brotli -9 < packages.json > $packages
    echo "file json-br $packages" >> $out/nix-support/hydra-build-products
  '';

  # --hard-dereference: reproducibility for src if auto-optimise-store = true
  #   Some context: https://github.com/NixOS/infra/issues/438
  distPhase = ''
    mkdir -p $out/tarballs

    {
      bash ${./tarball-file-list.sh} $src
      printf '%s\0' $(pwd)/{.version-suffix,.git-revision}
    } > tarball-files

    # The compression tasks are shortlived; use all available CPUs (-T0) to
    # prioritize fast channel advancement.
    XZ_OPT="-T0" tar \
      --create \
      --xz \
      --file=$out/tarballs/$releaseName.tar.xz \
      --absolute-names \
      --transform="s|^$src|$releaseName|g" \
      --transform="s|^$(pwd)|$releaseName|g" \
      --owner=0 \
      --group=0 \
      --numeric-owner \
      --format=gnu \
      --mtime="@$SOURCE_DATE_EPOCH" \
      --mode=ug+w \
      --hard-dereference \
      --no-recursion \
      --null \
      --files-from=tarball-files

    # A 128 MiB window (--long=27) lets zstd match data much further back than
    # the default 8 MiB, and is the largest that decoders accept by default.
    tar \
      --create \
      --use-compress-program="zstd -19 --long=27 -T0" \
      --file=$out/tarballs/$releaseName.tar.zst \
      --absolute-names \
      --transform="s|^$src|$releaseName|g" \
      --transform="s|^$(pwd)|$releaseName|g" \
      --owner=0 \
      --group=0 \
      --numeric-owner \
      --format=gnu \
      --mtime="@$SOURCE_DATE_EPOCH" \
      --mode=ug+w \
      --hard-dereference \
      --no-recursion \
      --null \
      --files-from=tarball-files
  '';
}
