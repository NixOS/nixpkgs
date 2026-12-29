let
  version = "10.7p2";

  gssapiPatch = {
    name = "gssapi.patch";
    url = "https://salsa.debian.org/ssh-team/openssh-gssapi/raw/debian/1%25${version}-1/debian/patches/gssapi.patch";
    hash = "sha256-WdXBUczGGSmM2fmr72+2wUtOEB2/1PpSbORoCzMxzvY=";
  };
in
import ./generic.nix {
  pname = "openssh-with-gssapi";
  inherit version;
  hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";
  extraDesc = " with GSSAPI support";

  extraPatches = fetchpatch: [ (fetchpatch gssapiPatch) ];

  extraPassthru = pkgs: {
    gssapiPatch = pkgs.fetchpatch gssapiPatch;
    updateScript = pkgs._experimental-update-script-combinators.sequence [
      (pkgs.gitUpdater {
        url = "https://salsa.debian.org/ssh-team/openssh-gssapi.git";
        rev-prefix = "debian/1%";
        rev-suffix = "-1";
      })
      {
        command = [
          (pkgs.lib.getExe' pkgs.common-updater-scripts "update-source-version")
          "openssh_gssapi"
          "--ignore-same-version"
          "--source-key=gssapiPatch"
        ];
        supportedFeatures = [ "silent" ];
      }
    ];
  };
}
