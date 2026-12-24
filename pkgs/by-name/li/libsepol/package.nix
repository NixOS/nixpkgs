{
  lib,
  stdenv,
  fetchurl,
  flex,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libsepol";
  version = "3.12.1";
  se_url = "https://github.com/SELinuxProject/selinux/releases/download";

  outputs = [
    "bin"
    "out"
    "dev"
    "man"
  ];

  src = fetchurl {
    url = "${finalAttrs.se_url}/v${finalAttrs.version}/libsepol-${finalAttrs.version}.tar.gz";
    hash = "sha256-y7v0hK5fH4x+zisES/ASLpUCaE60oGH1KoyitJ5ALmM=";
  };

  nativeBuildInputs = [ flex ];

  strictDeps = true;

  makeFlags = [
    "PREFIX=$(out)"
    "BINDIR=$(bin)/bin"
    "INCDIR=$(dev)/include/sepol"
    "INCLUDEDIR=$(dev)/include"
    "MAN3DIR=$(man)/share/man/man3"
    "MAN8DIR=$(man)/share/man/man8"
    "SHLIBDIR=$(out)/lib"
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    "DISABLE_SHARED=y"
  ]
  ++
    lib.optionals (stdenv.buildPlatform.parsed.kernel.name != stdenv.hostPlatform.parsed.kernel.name)
      [
        "OS=${if stdenv.hostPlatform.isDarwin then "Darwin" else "Linux"}"
      ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error";

  enableParallelBuilding = true;

  passthru = {
    inherit (finalAttrs) se_url;
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    description = "SELinux binary policy manipulation library";
    homepage = "https://github.com/SELinuxProject/selinux";
    platforms = lib.platforms.linux;
    # Note: changing maintainers here changes maintainers for all SELinux-related libraries
    maintainers = with lib.maintainers; [
      RossComputerGuy
      numinit
      naxdy
    ];
    license = lib.licenses.gpl2Plus;
    pkgConfigModules = [ "libsepol" ];
  };
})
