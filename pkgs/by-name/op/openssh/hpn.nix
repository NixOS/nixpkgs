import ./generic.nix {
  pname = "openssh-with-hpn";
  version = "10.7p2";
  hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";
  extraDesc = " with high performance networking patches";

  extraPatches =
    fetchpatch:
    let
      urlBase = "https://raw.githubusercontent.com/freebsd/freebsd-ports/d238b2ef69a0084534ebf3a33c4b96a489e87453/security/openssh-portable/files";
      noBlocklistdHpnGluePatch = "${urlBase}/extra-patch-no-blocklistd-hpn-glue";
      hpnPatch = "${urlBase}/extra-patch-hpn";
    in
    [
      # the blocklistd patch from FreeBSD ports is now required for HPN,
      # unless we apply this HPN glue patch
      (fetchpatch {
        name = "ssh-no-blocklistd-hpn-glue.patch";
        url = noBlocklistdHpnGluePatch;
        extraPrefix = "";
        hash = "sha256-QiPBQrcAQfFaFoTxY+mHoRO39+WTN1xTObEfE0i4mBM=";
      })

      # HPN Patch from FreeBSD ports
      (fetchpatch {
        name = "ssh-hpn-wo-channels.patch";
        url = hpnPatch;
        stripLen = 1;
        excludes = [ "channels.c" ];
        hash = "sha256-8MLBG+RzYIDOcM6IL8yR8osYT/6U6szW5APH6DHmaac=";
      })

      (fetchpatch {
        name = "ssh-hpn-channels.patch";
        url = hpnPatch;
        extraPrefix = "";
        includes = [ "channels.c" ];
        hash = "sha256-pDLUbjv5XIyByEbiRAXC3WMUPKmn15af1stVmcvr7fE=";
      })
    ];

  extraConfigureFlags = [ "--with-hpn" ];

  maintainers = lib: with lib.maintainers; [ abbe ];
}
