{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  fetchurl,
  flex,
  bison,
  bc,
  cpio,
  perl,
  elfutils,
  python3,
  lld,
  apple-sdk_15,
  darwinMinVersionHook,
  variant ? null,
}:

assert lib.elem variant [
  null
  "sev"
  "tdx"
];

stdenv.mkDerivation (finalAttrs: {
  pname = "libkrunfw" + lib.optionalString (variant != null) "-${variant}";
  version = "6.0.0";

  kernelRev = "68236f25ff94d308744506a41071f9e5bea49e88";
  kernelSrc = fetchurl {
    url = "https://github.com/libkrun/linux/archive/${finalAttrs.kernelRev}.tar.gz";
    name = "libkrunfw-linux-${finalAttrs.kernelRev}.tar.gz";
    hash = "sha256-WNavXAkHqUU4QwMBk/3yNr+3fnVgXCWzWoeFvK96frE=";
  };

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "libkrun";
    repo = "libkrunfw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SMuGcNcS4vGPmk6Yr3Xk6Mrp3Ly8IBZFCWolEKKQRCI=";
  };

  depsBuildBuild = [
    buildPackages.stdenv.cc
  ];

  nativeBuildInputs = [
    flex
    bison
    bc
    cpio
    perl
    python3
    python3.pkgs.pyelftools
  ]
  ++ lib.optionals stdenv.buildPlatform.isDarwin [
    lld
  ];

  buildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      elfutils
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      apple-sdk_15
      (darwinMinVersionHook "15.4")
    ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "KERNEL_TARBALL=${finalAttrs.kernelSrc}"
    "KERNEL_SOURCES=linux-${finalAttrs.kernelRev}"
  ]
  ++ lib.optionals (variant == "sev") [
    "SEV=1"
  ]
  ++ lib.optionals (variant == "tdx") [
    "TDX=1"
  ]
  ++ lib.optionals stdenv.buildPlatform.isDarwin [
    "MACOS_BUILDER=native"
    "KERNEL_MAKE=make"
    "KERNEL_CC:=$(CC)"
    "KERNEL_LD:=ld.lld"
    "KERNEL_AR:=$(AR)"
    "KERNEL_NM:=$(NM)"
    "KERNEL_OBJCOPY:=$(OBJCOPY)"
    "KERNEL_OBJDUMP:=$(OBJDUMP)"
    "KERNEL_STRIP:=$(STRIP)"
    "KERNEL_READELF:=$(READELF)"
    "KERNEL_HOSTCC:=$(CC_FOR_BUILD)"
  ];

  env = {
    NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = true;
    NIX_CFLAGS_COMPILE = toString (
      lib.optionals stdenv.hostPlatform.isAarch64 [
        # Fixes https://github.com/containers/libkrunfw/issues/55
        "-march=armv8-a+crypto"
      ]
      ++ lib.optionals stdenv.cc.isClang [
        "-Wno-unused-command-line-argument"
        "-Wno-error=int-conversion"
      ]
    );
  };

  hardeningDisable = lib.optionals stdenv.cc.isClang [
    "zerocallusedregs"
  ];

  enableParallelBuilding = true;

  meta = {
    description = "Dynamic library bundling the guest payload consumed by libkrun";
    homepage = "https://github.com/libkrun/libkrunfw";
    license = with lib.licenses; [
      lgpl2Only
      lgpl21Only
    ];
    maintainers = with lib.maintainers; [
      nickcao
      RossComputerGuy
      nrabulinski
    ];
    platforms = [
      "x86_64-linux"
    ]
    ++ lib.optionals (variant == null) (
      [
        "aarch64-linux"
        "riscv64-linux"
      ]
      ++ lib.platforms.darwin
    );
  };
})
