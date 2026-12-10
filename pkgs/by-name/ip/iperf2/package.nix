{
  lib,
  stdenv,
  fetchurl,
  versionCheckHook,
  pkgsCross,
  nixosTests,
  # Professional edition: server-side --permit-key access control and UDP L4S.
  enableProfessional ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "iperf";
  version = "2.2.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "mirror://sourceforge/iperf2/files/iperf-${finalAttrs.version}.tar.gz";
    hash = "sha256-QAjh3HzetoYFdH4R6VSlsl9GRqttcSB9l5rOxd59OFo=";
  };

  patches = [
    # https://sourceforge.net/p/iperf2/code/ci/af46d8790d8f688958f9d041a6a34bee756b4e9e/
    # On SIGHUP, --permit-key-file was reloaded only after the next client,
    # which was still checked against the old keys.
    # Remove when bumping past 2.2.2.
    ./permit-key-reload.patch
  ];

  # The professional edition puts the build user in its version string, and
  # that differs between Darwin builders.
  postPatch = ''
    substituteInPlace configure \
      --replace-fail '`whoami 2>/dev/null || id -un 2>/dev/null`' 'nixbld'
  '';

  configureFlags = [
    "--enable-fastsampling"
    (lib.enableFeature enableProfessional "professional")
  ];

  makeFlags = [ "AR:=$(AR)" ];

  postInstall = ''
    mv $out/bin/iperf $out/bin/iperf2
    ln -s $out/bin/iperf2 $out/bin/iperf
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    professional = enableProfessional;
    tests = {
      cross-aarch64 = pkgsCross.aarch64-multiplatform.iperf2;
      nixos = nixosTests.iperf2;
    };
  };

  meta = {
    homepage = "https://sourceforge.net/projects/iperf2/";
    description = "Tool to measure IP bandwidth using UDP or TCP";
    platforms = lib.platforms.unix;
    license = [
      lib.licenses.ncsa
    ]
    # src/prague_cc.cpp, for UDP L4S
    ++ lib.optional enableProfessional lib.licenses.asl20;
    mainProgram = "iperf2";
    maintainers = with lib.maintainers; [ randomizedcoder ];

    # prioritize iperf3
    priority = 10;
  };
})
