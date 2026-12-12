{
  lib,
  stdenv,
  fetchurl,
  fetchpatch2,
  getopt,
  util-linuxMinimal,
  which,
  gperf,
  nix-update-script,
  python3Packages,
  testers,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libseccomp";
  version = "2.6.2";

  src = fetchurl {
    url = "https://github.com/seccomp/libseccomp/releases/download/v${finalAttrs.version}/libseccomp-${finalAttrs.version}.tar.gz";
    hash = "sha256-a4RdNSxteIfY0TTEPYaFDUD13O4RrRZ1wYGXrk2GnUI=";
  };

  patches = lib.optionals stdenv.hostPlatform.isElbrus [
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/899b7aba1a12f7028866e56137d6781941d3f336.patch";
      hash = "sha256-WiuasvoHt/GIgaOxOkDZzjnVMUCzyXwP6svU1XPUQUQ=";
    })
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/9d9165d71763143d71198ad1f47e2d0efae5aa25.patch";
      hash = "sha256-AeX+MYRDLdgRSwhTE5RmKEw1qXABNTWK7odT6dateOI=";
    })
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/4d025873510ca2305215e14f6e5a247235c1816b.patch";
      excludes = [
        ".gitignore"
      ];
      hash = "sha256-qIClyOgVuIHFX19DVdRV9VyZ7XAPRgV25WLonq2iHqI=";
    })
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/f51e1857530bfa5984cb38e5fbeaf0e28e8ac45c.patch";
      hash = "sha256-vl9OBisSkb910OcXS4WgDwLWpwq/oJymC5s0dzXN3Kc=";
    })
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/c180b817c38601d80444de2531bf7b9599e54112.patch";
      hash = "sha256-DHn9FPz3x97bGrpWPsTef+gWBpT0t7x0HIfZmP1C7Lw=";
    })
    (fetchpatch2 {
      url = "https://git.openelbrus.ru/arrowd/libseccomp/-/commit/f5d569a04be005aca58002db4cb0fed2c983eb04.patch";
      hash = "sha256-T8MnyhKzqiKx7QsJXUBN3SDF2KyklBBf83sanc+ztFM=";
    })
  ];

  outputs = [
    "out"
    "lib"
    "dev"
    "man"
    "pythonsrc"
  ];

  nativeBuildInputs = [
    gperf
  ]
  ++ lib.optionals stdenv.hostPlatform.isElbrus [
    python3Packages.python
    autoreconfHook
  ];

  buildInputs = [ getopt ];

  strictDeps = true;

  postPatch = ''
    patchShebangs .
  ''
  + lib.optionalString stdenv.hostPlatform.isElbrus ''
    chmod +x src/merge-syscalls-csvs.py
    patchShebangs --build src/merge-syscalls-csvs.py
  '';

  # FIXME: This is clearly not how this is supposed to work
  ${if stdenv.hostPlatform.isElbrus then "NIX_CFLAGS_COMPILE" else null} =
    "-DEM_MCST_ELBRUS=175 -DAUDIT_ARCH_E2K=0xC00000AF";

  nativeCheckInputs = [
    util-linuxMinimal
    which
  ];
  doCheck = !(stdenv.targetPlatform.useLLVM or false);

  # Hack to ensure that patchelf --shrink-rpath get rids of a $TMPDIR reference.
  preFixup = "rm -rfv src";

  # Copy the python module code into a tarball that we can export and use as the
  # src input for buildPythonPackage calls
  postInstall = ''
    cp -R ./src/python/ tmp-pythonsrc/
    tar -zcf $pythonsrc --mtime="@$SOURCE_DATE_EPOCH" --sort=name --transform s/tmp-pythonsrc/python-foundationdb/ ./tmp-pythonsrc/
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (python3Packages) seccomp;
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "High level library for the Linux Kernel seccomp filter";
    mainProgram = "scmp_sys_resolver";
    homepage = "https://github.com/seccomp/libseccomp";
    license = lib.licenses.lgpl21Only;
    platforms = lib.platforms.linux;
    badPlatforms = [
      "alpha-linux"
      "e2k-linux"
      "m68k-linux"
      "microblaze-linux"
      "microblazeel-linux"
      "riscv32-linux"
      "sparc-linux"
      "sparc64-linux"
    ];
    maintainers = with lib.maintainers; [ thoughtpolice ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "libseccomp_project" finalAttrs.version;
    pkgConfigModules = [ "libseccomp" ];
  };
})
