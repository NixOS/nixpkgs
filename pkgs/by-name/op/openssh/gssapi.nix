import ./generic.nix {
  pname = "openssh-with-gssapi";
  version = "10.7p2";
  hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";
  extraDesc = " with GSSAPI support";

  extraPatches = fetchpatch: [
    (fetchpatch {
      name = "gssapi.patch";
      url = "https://salsa.debian.org/ssh-team/openssh-gssapi/raw/debian/1%2510.7p2-1/debian/patches/gssapi.patch";
      hash = "sha256-WdXBUczGGSmM2fmr72+2wUtOEB2/1PpSbORoCzMxzvY=";
    })
  ];
}
