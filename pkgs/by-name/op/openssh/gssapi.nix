import ./generic.nix {
  pname = "openssh-with-gssapi";
  version = "10.6p2";
  hash = "sha256-muRIcgkM8vBrPPn/FH5/FvMJZxNAdj7S+ZJIOYrinVs=";
  extraDesc = " with GSSAPI support";

  extraPatches = fetchpatch: [
    (fetchpatch {
      name = "gssapi.patch";
      url = "https://salsa.debian.org/ssh-team/openssh-gssapi/raw/debian/1%2510.6p1-1/debian/patches/gssapi.patch";
      hash = "sha256-/gxGxXHyXo4xJXdoZiGSvKfej3Uws1vuzZUZXgZ2UwY=";
    })
  ];
}
