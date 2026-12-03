{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libcap,
  linux-pam,
  audit,
  libselinux,
  libxcrypt,
  nix-update-script,
  testers,
  withPAM ? true,
  withSELinux ? false,
  withAudit ? false,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openrc";
  version = "0.64.4";

  __structuredAttrs = true;

  strictDeps = true;

  src = fetchFromGitHub {
    owner = "OpenRC";
    repo = "openrc";
    tag = finalAttrs.version;
    hash = "sha256-wgNC93DwjdJe0uBw8esD5r/cRfR5bxoXhBfO1ajGdOw=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libcap
  ]
  ++ lib.optionals withPAM [ linux-pam ]
  ++ lib.optionals withSELinux [
    libselinux
    libxcrypt
  ]
  ++ lib.optionals withAudit [ audit ];

  patches = [
    # Meson creates runlevel symlinks with `sysconfdir/init.d/service` as
    # target. With Nix's relative sysconfdir this resolves inside the runlevel
    # directory, producing broken links. Point them at the init.d directory
    # installed next to runlevels instead.
    ./fix-runlevel-symlinks.patch
  ];

  postPatch = ''
    # Preserve the existing PATH on NixOS so store-path tools (grep, coreutils,
    # util-linux, start-stop-daemon) remain available. The upstream sanitizer
    # drops @BINDIR@/@SBINDIR@ and only appends already-sanitized entries.
    substituteInPlace sh/functions.sh.in \
      --replace-fail \
        'export PATH="@LIBEXECDIR@/bin:/bin:/sbin:/usr/bin:/usr/sbin:@LOCAL_PREFIX@/bin:@LOCAL_PREFIX@/sbin$(_sanitize_path)"' \
        'export PATH="@LIBEXECDIR@/bin:@BINDIR@:@SBINDIR@''${PATH:+:}$PATH"'

    # Bake /etc as the runtime sysconfdir (NixOS configuration lives there).
    # Keep meson's sysconfdir option at its default so files install into
    # $out/etc rather than trying to write to /etc.
    substituteInPlace meson.build \
      --replace-fail "init_d_conf_data.set('SYSCONFDIR', get_option('sysconfdir'))" \
                     "init_d_conf_data.set('SYSCONFDIR', '/etc')"
    substituteInPlace src/librc/meson.build \
      --replace-fail "rc_h_conf_data.set('SYSCONFDIR', get_option('sysconfdir'))" \
                     "rc_h_conf_data.set('SYSCONFDIR', '/etc')" \
      --replace-fail "sysconfdir = get_option('sysconfdir')" \
                     "sysconfdir = '/etc'"
  '';

  doCheck = true;

  nativeCheckInputs = [ versionCheckHook ];

  mesonFlags = (
    with lib;
    [
      (mesonBool "pam" withPAM)
      (mesonEnable "selinux" withSELinux)
      (mesonEnable "audit" withAudit)
      (mesonBool "pkgconfig" true)
      (mesonBool "sysvinit" false)
      (mesonBool "newnet" false)
      (mesonOption "local_prefix" "/usr/local")
    ]
  );

  passthru = {
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "rc-status --version";
      };
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Dependency-based init system that works with the system-provided init program";
    homepage = "https://github.com/OpenRC/openrc";
    downloadPage = "https://github.com/OpenRC/openrc";
    changelog = "https://github.com/OpenRC/openrc/blob/${finalAttrs.src.tag}/NEWS.md";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    mainProgram = "rc-status";
    pkgConfigModules = [
      "einfo"
      "openrc"
    ];
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
