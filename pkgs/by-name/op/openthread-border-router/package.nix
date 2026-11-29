{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  systemdLibs,
  dbus,
  protobuf,
  jsoncpp,
  nodejs,
  cjson,
  bashNonInteractive,
  buildNpmPackage,
  libnftnl,
  libmnl,
  readline,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openthread-border-router";
  version = "2026.11.0";

  src = fetchFromGitHub {
    owner = "openthread";
    repo = "ot-br-posix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bjzfi2w3atDCWMJwZ71nDx2SCDrkNZsujOmtsLMjaEA=";
    fetchSubmodules = true;
  };

  frontendModules = buildNpmPackage {
    pname = "${finalAttrs.pname}-frontend";
    inherit (finalAttrs) version;
    src = "${finalAttrs.src}/src/web/web-service/frontend";
    npmDepsHash = "sha256-8KenFVtfxC0jkfZHHuYeV2Dj2kmzHUQTeACvRtOyZLA=";
    dontNpmBuild = true;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    cmake
    nodejs
  ];

  # Adding npmConfigHook and manually passing fetchNpmDeps was resulting in ENOTCACHED errors
  postConfigure = ''
    ln -sf ${finalAttrs.frontendModules}/lib/node_modules/otbr-web/node_modules ./src/web/web-service/frontend/
  '';

  buildInputs = [
    systemdLibs
    protobuf
    jsoncpp
    dbus
    cjson
    (lib.getBin bashNonInteractive)
    libnftnl
    libmnl
    readline
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" false)
    (lib.cmakeBool "INSTALL_SYSTEMD_UNIT" false)
    (lib.cmakeBool "OTBR_REST" true)

    # OpenThread's built-in mDNS publisher (upstream default). No Avahi daemon needed.
    (lib.cmakeFeature "OTBR_MDNS" "openthread")

    (lib.cmakeBool "OTBR_WEB" true)
    (lib.cmakeBool "OTBR_NAT64" true)
    (lib.cmakeBool "OTBR_BACKBONE_ROUTER" true)
    (lib.cmakeBool "OTBR_BORDER_ROUTING" true)
    (lib.cmakeBool "OTBR_DBUS" true)
    (lib.cmakeBool "OTBR_TREL" true)
    (lib.cmakeBool "OTBR_NFTABLES" true)
    (lib.cmakeFeature "OT_READLINE" "readline")

    (lib.cmakeFeature "OTBR_VERSION" finalAttrs.version)
    # otbr-agent aborts on startup with "Vendor name must be set." unless a vendor
    # and product name are baked in at build time.
    (lib.cmakeFeature "OTBR_VENDOR_NAME" "NixOS")
    (lib.cmakeFeature "OTBR_PRODUCT_NAME" "OpenThread Border Router")
    # OTBR_MDNS=openthread turns on the OT-core advertising and discovery proxies by default.
    # The discovery proxy gives us the DNS-SD server OTBR_DNS_UPSTREAM_QUERY needs.
    (lib.cmakeBool "OTBR_DNS_UPSTREAM_QUERY" true)

    (lib.cmakeBool "OT_CHANNEL_MANAGER" true)
    (lib.cmakeBool "OT_CHANNEL_MONITOR" true)
    # Recover from an RCP failure (e.g. a radio tx timeout) in-process, with a Spinel reset and a
    # state restore, instead of exiting. OpenThread's default of 0 turns each one into a restart
    # of otbr-agent. Matches OpenThread's own POSIX build (script/cmake-build) and the Home
    # Assistant OTBR add-on.
    (lib.cmakeFeature "OT_RCP_RESTORATION_MAX_COUNT" "2")

    # OpenThread logs go to syslog, which timestamps them and carries the level as the priority.
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" (toString [
      "-DOPENTHREAD_CONFIG_LOG_PREPEND_UPTIME=0"
      "-DOPENTHREAD_CONFIG_LOG_PREPEND_LEVEL=0"
    ]))

    # Required by protobuf
    (lib.cmakeFeature "CMAKE_CXX_STANDARD" "17")
  ];

  meta = {
    description = "Thread border router for POSIX-based platforms";
    homepage = "https://github.com/openthread/ot-br-posix";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      jamiemagee
      leonm1
      mrene
    ];
    mainProgram = "ot-ctl";
    platforms = lib.platforms.linux;
  };
})
