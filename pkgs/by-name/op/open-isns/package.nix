{
  lib,
  stdenv,
  pkg-config,
  meson,
  ninja,
  openssl,
  fetchFromGitHub,
  versionCheckHook,
  testers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "open-isns";
  version = "0.103";

  src = fetchFromGitHub {
    owner = "open-iscsi";
    repo = "open-isns";
    tag = "v${finalAttrs.version}";
    hash = "sha256-buqQMsoxRCbWiBDq0XAg93J7bjbdxeIernV8sDVxCAA=";
  };

  # The location of /var/lib is not made configurable in the meson.build file
  postPatch = ''
    substituteInPlace meson.build \
        --replace-fail "/var/lib" "$out/var/lib"
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];
  propagatedBuildInputs = [ openssl ];

  strictDeps = true;

  outputs = [
    "out"
    "lib"
    "dev"
    "man"
  ];

  configureFlags = [ "--enable-shared" ];

  mesonFlags = [
    (lib.mesonEnable "slp" false) # openslp is not maintained and labeled unsafe
    (lib.mesonOption "systemddir" "${placeholder "out"}/lib/systemd")
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/isnsadm";

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "iSNS server and client for Linux";
    license = lib.licenses.lgpl21Only;
    homepage = "https://github.com/open-iscsi/open-isns";
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.markuskowa ];
    pkgConfigModules = [ "libisns" ];
  };
})
