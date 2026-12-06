# SPDX-License-Identifier: Apache-2.0
{
  lib,
  stdenv,
  fetchurl,
  autoconf,
  fuse3,
  pkg-config,
  zlib,
  runCommandCC,
  python3,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libvhdi";
  version = "20260901";

  src = fetchurl {
    url = "https://github.com/libyal/libvhdi/releases/download/${finalAttrs.version}/libvhdi-alpha-${finalAttrs.version}.tar.gz";
    hash = "sha256-tcbxC5S96luQL8dKmE8K5MKbm7JPgbYxjFs41gu6JPI=";
  };

  strictDeps = true;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    fuse3
    zlib
  ];

  configureFlags = [
    "--enable-python=no"
    "--with-libfuse=yes"
    "--enable-multi-threading-support"
    "--enable-wide-character-type"
  ];

  enableParallelBuilding = true;
  doCheck = true;
  nativeCheckInputs = [ autoconf ];
  preCheck = ''
    patchShebangs tests
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    "$out/bin/vhdiinfo" -V
    "$out/bin/vhdimount" -V
    readelf -d "$out/bin/vhdimount" > vhdimount.dynamic
    grep -F 'Shared library: [libfuse3.so.' vhdimount.dynamic
    if grep -Fq 'Shared library: [libfuse.so.' vhdimount.dynamic; then
      echo 'vhdimount unexpectedly links to FUSE 2' >&2
      exit 1
    fi

    runHook postInstallCheck
  '';

  passthru = {
    fuseBackend = "fuse3";
    updateScript = nix-update-script { };
    tests.fixed-vhd =
      runCommandCC "libvhdi-test-fixed-vhd"
        {
          nativeBuildInputs = [
            pkg-config
            python3
          ];
          buildInputs = [ finalAttrs.finalPackage ];
        }
        ''
          python3 ${./tests/make-fixed-vhd.py} fixture.vhd
          ${lib.getExe finalAttrs.finalPackage} fixture.vhd > vhdiinfo.txt
          grep -E 'Disk type[[:space:]]*:[[:space:]]*Fixed$' vhdiinfo.txt

          $CC -Wall -Wextra -Werror $(pkg-config --cflags libvhdi) \
            ${./tests/read-vhd.c} -o read-vhd $(pkg-config --libs libvhdi)
          ./read-vhd fixture.vhd
          touch "$out"
        '';
  };

  meta = {
    description = "Library and tools to access VHD and VHDX images";
    homepage = "https://github.com/libyal/libvhdi";
    changelog = "https://github.com/libyal/libvhdi/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.declarative-dale ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "vhdiinfo";
    pkgConfigModules = [ "libvhdi" ];
  };
})
