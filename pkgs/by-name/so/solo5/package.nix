{
  lib,
  stdenv,
  fetchurl,
  dosfstools,
  libseccomp,
  makeWrapper,
  mtools,
  parted,
  pkg-config,
  qemu_test,
  syslinux,
  util-linux,
}:

let
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.13.1";
=======
<<<<<<< HEAD
  version = "0.13.1";
=======
  version = "0.14.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.14.0";
=======
  version = "0.13.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # list of all theoretically available targets
  targets = [
    "genode"
    "hvt"
    "muen"
    "spt"
    "virtio"
    "xen"
  ];
in
stdenv.mkDerivation {
  pname = "solo5";
  inherit version;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = lib.optional (stdenv.hostPlatform.isLinux) libseccomp;

  src = fetchurl {
    url = "https://github.com/Solo5/solo5/releases/download/v${version}/solo5-v${version}.tar.gz";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Fbu2XnLb6yBmiMJD5eqejlVpi68yvMRggYrhXtDdQ0Y=";
=======
<<<<<<< HEAD
    hash = "sha256-Fbu2XnLb6yBmiMJD5eqejlVpi68yvMRggYrhXtDdQ0Y=";
=======
    hash = "sha256-MXZnfmmuoi7uw+wiMW463LNxyMgJzKwOp48951IytWI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-MXZnfmmuoi7uw+wiMW463LNxyMgJzKwOp48951IytWI=";
=======
    hash = "sha256-Fbu2XnLb6yBmiMJD5eqejlVpi68yvMRggYrhXtDdQ0Y=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  configurePhase = ''
    runHook preConfigure
    sh configure.sh --prefix=/
    runHook postConfigure
  '';

  enableParallelBuilding = true;

  separateDebugInfo = true;
  # debugging requires information for both the unikernel and the tender

  installPhase = ''
    runHook preInstall
    export DESTDIR=$out
    export PREFIX=$out
    make install

    substituteInPlace $out/bin/solo5-virtio-mkimage \
      --replace "/usr/lib/syslinux" "${syslinux}/share/syslinux" \
      --replace "/usr/share/syslinux" "${syslinux}/share/syslinux" \
      --replace "cp " "cp --no-preserve=mode "

    wrapProgram $out/bin/solo5-virtio-mkimage \
      --prefix PATH : ${
        lib.makeBinPath [
          dosfstools
          mtools
          parted
          syslinux
        ]
      }

    runHook postInstall
  '';

  doCheck = stdenv.hostPlatform.isLinux;
  nativeCheckInputs = [
    util-linux
    qemu_test
  ];
  checkPhase = ''
    runHook preCheck
    patchShebangs tests
    substituteInPlace scripts/virtio-run/solo5-virtio-run.sh \
      --replace " -no-acpi" ""
    ./tests/bats-core/bats ./tests/tests.bats
    runHook postCheck
  '';

  meta = {
    description = "Sandboxed execution environment";
    homepage = "https://github.com/solo5/solo5";
    license = lib.licenses.isc;
    platforms = lib.mapCartesianProduct ({ arch, os }: "${arch}-${os}") {
      arch = [
        "aarch64"
        "x86_64"
      ];
      os = [
        "freebsd"
        "genode"
        "linux"
        "openbsd"
      ];
    };
  };

}
