{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  pkg-config,
  libnl,
  openssl,
  nixosTests,
  sqlite ? null,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hostapd";
  version = "2.11";

  src = fetchurl {
    url = "https://w1.fi/releases/hostapd-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-Kz+stjL9T2XjL0v4Kna0tyxQH5laT2LjMCGf567RdHo=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libnl
    openssl
    sqlite
  ];

  patches = [
    (fetchurl {
      # Note: fetchurl seems to be unhappy with openwrt git
      # server's URLs containing semicolons. Using the github mirror instead.
      url = "https://raw.githubusercontent.com/openwrt/openwrt/eefed841b05c3cd4c65a78b50ce0934d879e6acf/package/network/services/hostapd/patches/300-noscan.patch";
      sha256 = "08p5frxhpq1rp2nczkscapwwl8g9nc4fazhjpxic5bcbssc3sb00";
    })

    # Security advisory 2026-1 patches for hostapd 2.11.
    # Patches 2,3 and 5 are omitted here as they are exclusive to wpa_supplicant
    # Details: https://w1.fi/security/2026-1/
    (fetchpatch {
      url = "https://w1.fi/security/2026-1/0001-AP-MLD-Fix-link-ID-validation-in-Basic-MLE-parsing.patch";
      hash = "sha256-mi4n9kR8CKwwIr1bBjmTZDwM3ohc+E3ITT9z8FwDFQI=";
    })
    (fetchpatch {
      url = "https://w1.fi/security/2026-1/0004-AP-MLD-Verify-AP-MLD-link-ID-validity-before-updatin.patch";
      hash = "sha256-Kw1xJUpVrZofPlHRzjNm/sVqkEyww342nL1g/BncX1U=";
    })

    # CVE-2025-24912: https://jvn.jp/en/jp/JVN19358384/
    (fetchpatch {
      name = "CVE-2025-24912-1.patch";
      url = "https://w1.fi/cgit/hostap/patch/?id=726432d7622cc0088ac353d073b59628b590ea44";
      hash = "sha256-C1V+WiUnmQwAZcJdbZluOejv3fSu7wmS24OeBjply/o=";
    })
    (fetchpatch {
      name = "CVE-2025-24912-2.patch";
      url = "https://w1.fi/cgit/hostap/patch/?id=339a334551ca911187cc870f4f97ef08e11db109";
      hash = "sha256-8NtSLj5ASnNZ9A2MdiSYoa1Fv+t/vmTX1JinfA/bI9Y=";
    })

    # Hostap security advisory 2026-5: https://w1.fi/security/2026-5/
    (fetchpatch {
      name = "hostap-2026-5.patch";
      url = "https://git.w1.fi/cgit/hostap/patch/?id=aa02cfa569477f67f3915c8b9a83d1a7ca93693d";
      hash = "sha256-Ui7lc0YVBhrC9WO+V85f1e7iFPiVtaIviDqcaKX8ZUM=";
    })
  ];

  outputs = [
    "out"
    "man"
  ];

  # Based on hostapd's defconfig. Only differences are tracked.
  extraConfig = ''
    # Use epoll(7) instead of select(2) on linux
    CONFIG_ELOOP_EPOLL=y

    # Drivers
    CONFIG_DRIVER_WIRED=y
    CONFIG_DRIVER_NONE=y

    # Integrated EAP server
    CONFIG_EAP_SIM=y
    CONFIG_EAP_AKA=y
    CONFIG_EAP_AKA_PRIME=y
    CONFIG_EAP_PAX=y
    CONFIG_EAP_PSK=y
    CONFIG_EAP_PWD=y
    CONFIG_EAP_SAKE=y
    CONFIG_EAP_GPSK=y
    CONFIG_EAP_GPSK_SHA256=y
    CONFIG_EAP_FAST=y
    CONFIG_EAP_IKEV2=y
    CONFIG_EAP_TNC=y
    CONFIG_EAP_EKE=y

    CONFIG_TLS=openssl
    CONFIG_TLSV11=y
    CONFIG_TLSV12=y

    CONFIG_SAE=y
    CONFIG_SAE_PK=y

    CONFIG_OWE=y
    CONFIG_OCV=y

    # TKIP is considered insecure and upstream support will be removed in the future
    CONFIG_NO_TKIP=y

    # Misc
    CONFIG_RADIUS_SERVER=y
    CONFIG_MACSEC=y
    CONFIG_DRIVER_MACSEC_LINUX=y
    CONFIG_FULL_DYNAMIC_VLAN=y
    CONFIG_VLAN_NETLINK=y
    CONFIG_GETRANDOM=y
    CONFIG_INTERWORKING=y
    CONFIG_HS20=y
    CONFIG_FST=y
    CONFIG_FST_TEST=y
    CONFIG_ACS=y
    CONFIG_WNM=y
    CONFIG_MBO=y
    CONFIG_WPA_CLI_EDIT=y

    CONFIG_IEEE80211R=y
    CONFIG_IEEE80211W=y
    CONFIG_IEEE80211N=y
    CONFIG_IEEE80211AC=y
    CONFIG_IEEE80211AX=y
    CONFIG_IEEE80211BE=y
  ''
  + lib.optionalString (sqlite != null) ''
    CONFIG_SQLITE=y
  '';

  configurePhase = ''
    cd hostapd
    cp -v defconfig .config
    printf "%s" "$extraConfig" >> .config
    cat -n .config
    substituteInPlace Makefile --replace /usr/local $out
    export NIX_CFLAGS_COMPILE="$NIX_CFLAGS_COMPILE $(pkg-config --cflags libnl-3.0)"
  '';

  preInstall = "mkdir -p $out/bin";
  postInstall = ''
    install -vD hostapd.8 -t $man/share/man/man8
    install -vD hostapd_cli.1 -t $man/share/man/man1
  '';

  passthru.tests = {
    inherit (nixosTests) wpa_supplicant;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://w1.fi/hostapd/";
    description = "User space daemon for access point and authentication servers";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ oddlama ];
    platforms = lib.platforms.linux;
  };
})
