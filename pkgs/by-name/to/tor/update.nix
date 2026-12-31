{
  lib,
  writeShellApplication,
  common-updater-scripts,
  coreutils,
  curl,
  gnupg,
  nix,
}:

let
  downloadPageUrl = "https://dist.torproject.org";

  # See https://support.torproject.org/little-t-tor/#fetching-the-tor-developers-key
  signingKeys = [
    "514102454D0A87DB0767A1EBBE6A0531C18A9179" # Alexander Færøy
    "B74417EDDF22AC9F9E90F49142E86A2A11F48D36" # David Goulet
    "2133BC600AB133E1D826D173FE43009C4607B1FB" # Nick Mathewson
  ];
in
writeShellApplication {
  name = "update-tor";
  runtimeInputs = [
    common-updater-scripts
    coreutils
    curl
    gnupg
    nix
  ];

  text = ''
    set -eux

    HOME=$(mktemp -d)
    GNUPGHOME=$(mktemp -d)
    export GNUPGHOME
    trap 'rm -rf "$HOME" "$GNUPGHOME"' EXIT

    version=$(
      list-directory-versions --pname tor --url "${downloadPageUrl}" --extra-regex '[0-9]+(\.[0-9]+)+' \
      | sort --version-sort \
      | tail -n1
    )
    baseUrl="${downloadPageUrl}/tor-$version.tar.gz"

    curl -fsS -o "$HOME/sha256sum" "$baseUrl.sha256sum"
    curl -fsS -o "$HOME/sha256sum.asc" "$baseUrl.sha256sum.asc"

    gpg --batch --recv-keys ${lib.concatStringsSep " " (map (x: "'${x}'") signingKeys)}
    gpg --batch --verify "$HOME/sha256sum.asc" "$HOME/sha256sum"

    hexHash=$(cut -d ' ' -f1 "$HOME/sha256sum")
    sriHash=$(nix hash convert --hash-algo sha256 --from base16 --to sri "$hexHash")
    update-source-version tor "$version" "$sriHash"
  '';
}
