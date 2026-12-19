{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  zsh,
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
  rcPath ? [
    "/etc"
    "/run/units/.db/openrc"
  ],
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

  doCheck = true;

  nativeCheckInputs = [ versionCheckHook ];

  mesonFlags = with lib; [
    (mesonBool "pam" withPAM)
    (mesonBool "pkgconfig" true)
    (mesonBool "sysvinit" false)
    (mesonBool "zsh-completions" true)
    (mesonEnable "selinux" withSELinux)
    (mesonBool "newnet" false)
    (mesonEnable "audit" withAudit)
    (mesonOption "local_prefix" "/usr/local")
    (mesonOption "sysconfdir" "${placeholder "out"}/etc")
    (mesonOption "shell" "${lib.getExe zsh}")
    (mesonOption "rc_path" (lib.concatStringsSep "," rcPath))
  ];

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
