{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  flex,
  db4,
  gettext,
  ninja,
  audit,
  linuxHeaders,
  libxcrypt,
  bash,
  bashNonInteractive,
  meson,
  pkg-config,
  systemdLibs,
  docbook5,
  libxslt,
  libxml2,
  libselinux,
  w3m-batch,
  findXMLCatalogs,
  docbook_xsl_ns,
  withLogind ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  withAudit ?
    lib.meta.availableOn stdenv.hostPlatform audit
    # cross-compilation only works from platforms with linux headers
    && lib.meta.availableOn stdenv.buildPlatform linuxHeaders,
  debugMode ? false, # warning: slower execution due to debug makes VM tests fail!
  withSelinux ? false,
  # passthru
  nixosTests,
  testers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "linux-pam";
  version = "1.7.4";

  src = fetchFromGitHub {
    owner = "linux-pam";
    repo = "linux-pam";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CttInP+/NmG2tec7AS2MKcSDRAqsCfSVrB36yswDBpg=";
  };

  __structuredAttrs = true;

  patches = lib.optionals withSelinux [
    ./selinux-lockdir.patch
  ];

  # patching unix_chkpwd is required as the nix store entry does not have the necessary bits
  # .tarball-version / .release-date is used in pkg-config and manpages, and would otherwise
  # show as "${finalAttrs.version}.0.0", failing the pkg-config version check passthru
  postPatch = ''
    echo '${finalAttrs.version}' > .tarball-version
    echo 'nixpkgs' > .release-date
    substituteInPlace modules/module-meson.build \
      --replace-fail "sbindir / 'unix_chkpwd'" "'/run/wrappers/bin/unix_chkpwd'"
  '';

  outputs = [
    "out"
    "doc"
    "man"
    "scripts"
    # "modules"
  ];

  strictDeps = true;

  depsBuildBuild = [ buildPackages.stdenv.cc ];
  nativeBuildInputs = [
    flex
    meson
    ninja
    pkg-config
    gettext

    libxslt
    libxml2
    w3m-batch
    findXMLCatalogs
    docbook_xsl_ns
    docbook5
  ];

  buildInputs = [
    db4
    libxcrypt
    bash
  ]
  ++ lib.optionals withAudit [
    audit
  ]
  ++ lib.optionals withLogind [
    systemdLibs
  ]
  ++ lib.optionals withSelinux [
    libselinux
  ];

  enableParallelBuilding = true;

  mesonAutoFeatures = "auto";
  mesonFlags = [
    (lib.mesonEnable "logind" withLogind)
    (lib.mesonEnable "audit" withAudit)
    (lib.mesonEnable "pam_lastlog" (!stdenv.hostPlatform.isMusl)) # TODO: switch to pam_lastlog2, pam_lastlog is deprecated and broken on musl
    (lib.mesonEnable "pam_unix" true)
    (lib.mesonOption "sysconfdir" "etc") # relative to meson prefix, which is $out
    (lib.mesonEnable "elogind" false)
    (lib.mesonEnable "econf" false)
    (lib.mesonEnable "selinux" withSelinux)
    (lib.mesonEnable "nis" false)
    (lib.mesonBool "xtests" false)
    (lib.mesonBool "examples" false)
    (lib.mesonOption "vendordir" "${placeholder "out"}/etc")
  ]
  # warning: slower execution due to debug makes VM tests fail!
  ++ lib.optional debugMode (lib.mesonBool "pam-debug" true);

  postInstall = ''
    moveToOutput sbin/pam_namespace_helper $scripts
    moveToOutput etc/security/namespace.init $scripts
    mkdir -p $out/etc/pam.d
  '';

  doInstallCheck = true;

  preInstallCheck = ''
    touch $out/etc/pam.d/{dummy,other}
  '';

  # hack: pam tests try to read $vendordir/pam.d/{other,dummy} and fail if those don't exist
  # to make this work, we run the tests in installCheckPhase when $vendordir/pam.d exists
  # we also create and remove the required files for testing
  installCheckPhase = ''
    runHook preInstallCheck
    mesonCheckPhase
    runHook postInstallCheck
  '';

  postInstallCheck = ''
    rm $out/etc/pam.d/{dummy,other}
  '';

  outputChecks.out.disallowedRequisites = [
    bash
    bashNonInteractive
  ];

  passthru = {
    tests = {
      inherit (nixosTests)
        login
        login-nosuid
        pam-oath-login
        pam-u2f
        pam-lastlog
        shadow
        sssd-ldap
        ;
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
        versionCheck = true;
      };
    };
    updateScript = nix-update-script { };
  };

  meta = {
    changelog = "https://github.com/linux-pam/linux-pam/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/linux-pam/linux-pam";
    description = "Pluggable Authentication Modules, a flexible mechanism for authenticating user";
    platforms = lib.platforms.linux;
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ grimmauld ];
    badPlatforms = [ lib.systems.inspect.platformPatterns.isStatic ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "linux-pam" finalAttrs.version;
    pkgConfigModules = [
      "pamc"
      "pam_misc"
      "pam"
    ];
  };
})
