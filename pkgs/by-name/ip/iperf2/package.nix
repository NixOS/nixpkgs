{
  lib,
  stdenv,
  fetchurl,
  versionCheckHook,
  pkgsCross,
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

  configureFlags = [ "--enable-fastsampling" ];

  makeFlags = [ "AR:=$(AR)" ];

  postInstall = ''
    mv $out/bin/iperf $out/bin/iperf2
    ln -s $out/bin/iperf2 $out/bin/iperf
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.tests = {
    cross-aarch64 = pkgsCross.aarch64-multiplatform.iperf2;
  };

  meta = {
    homepage = "https://sourceforge.net/projects/iperf2/";
    description = "Tool to measure IP bandwidth using UDP or TCP";
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
    mainProgram = "iperf2";
    maintainers = with lib.maintainers; [ randomizedcoder ];

    # prioritize iperf3
    priority = 10;
  };
})
