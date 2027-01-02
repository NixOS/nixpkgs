{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  pkg-config,
  ninja,
  perl,
  util-linux,
  open-isns,
  openssl,
  kmod,
  bashNonInteractive,
  systemd,
  runtimeShell,
  udevCheckHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "open-iscsi";
  version = "2.1.13";

  src = fetchFromGitHub {
    owner = "open-iscsi";
    repo = "open-iscsi";
    tag = finalAttrs.version;
    hash = "sha256-omQ1cWVqAoIwKJRUUmGBLDyJy80Pwk3OnHWOrfzdvj8=";
  };

  nativeBuildInputs = [
    meson
    pkg-config
    ninja
    perl
    udevCheckHook
  ];
  buildInputs = [
    bashNonInteractive
    kmod
    open-isns
    openssl
    systemd
    util-linux
  ];

  strictDeps = true;

  preConfigure = ''
    # Build date gets embedded in the manual
    export KBUILD_BUILD_TIMESTAMP="$(date -u -d @$SOURCE_DATE_EPOCH)"
    patchShebangs .
  '';

  prePatch = ''
    sed -i '/install_dir: db_root/d' meson.build
  '';

  mesonFlags = [
    (lib.mesonOption "iscsi_sbindir" "${placeholder "out"}/sbin")
    (lib.mesonOption "rulesdir" "${placeholder "out"}/etc/udev/rules.d")
    (lib.mesonOption "systemddir" "${placeholder "out"}/lib/systemd")
    (lib.mesonOption "dbroot" "/etc/iscsi")
  ];

  doInstallCheck = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "High performance, transport independent, multi-platform implementation of RFC3720";
    license = lib.licenses.gpl2Plus;
    homepage = "https://www.open-iscsi.com";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      cleverca22
      zaninime
    ];
    pkgConfigModules = [ "libopeniscsiusr" ];
  };
})
