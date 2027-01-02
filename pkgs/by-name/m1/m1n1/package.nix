{
  lib,
  stdenv,
  fetchFromGitHub,
  imagemagick,
  python3Packages,
  nix-update-script,
  nixos-icons,
  buildPackages,
  customLogo ? "${nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png",
}:

let
  # m1n1's Rust code targets bare-metal AArch64 without an FPU.
  targetPlatform = lib.systems.elaborate {
    config = "${stdenv.hostPlatform.parsed.cpu.name}-none-elf";
    rust.rustcTarget = "${stdenv.hostPlatform.parsed.cpu.name}-unknown-none-softfloat";
  };
  rust = buildPackages.rust.override {
    stdenv = buildPackages.stdenv.override { inherit targetPlatform; };
  };
  rustPackages = rust.packages.stable.overrideScope (
    f: p: {
      rustc-unwrapped = p.rustc-unwrapped.override {
        stdenv = p.rustc-unwrapped.stdenv.override { inherit targetPlatform; };
      };
    }
  );
  rustPlatform = buildPackages.makeRustPlatform rustPackages;

in
stdenv.mkDerivation (finalAttrs: {
  pname = "m1n1";
  version = "2.0.1";

  env.M1N1_VERSION_TAG = "v${finalAttrs.version}";

  src = fetchFromGitHub {
    owner = "AsahiLinux";
    repo = "m1n1";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gDRCgDEOl87EbbZh0QMOQHPgY2YZSpLFgNsg8XzRuMk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version;
    src = "${finalAttrs.src}/rust";
    sourceRoot = "rust";
    hash = "sha256-7G9aTQEiQ8ocsY0gSoBg9A2cusfqR4a1nhFikpWMXAA=";
  };
  cargoRoot = "rust";

  postPatch = lib.optionalString (customLogo != null) ''
    magick ${customLogo} -resize 128x128 data/custom_128.png
    magick ${customLogo} -resize 256x256 data/custom_256.png
  '';

  nativeBuildInputs = [
    imagemagick
    rustPackages.rustc
    rustPackages.cargo
    rustPlatform.cargoSetupHook
  ];

  makeFlags = [
    "ARCH=${stdenv.cc.targetPrefix}"
    "RELEASE=1"
    "CHAINLOADING=1"
  ]
  ++ lib.optional (customLogo != null) "LOGO=custom";

  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 build/m1n1.bin -t $out/lib/m1n1/

    install -Dm644 3rdparty_licenses/LICENSE.* -t $out/share/doc/m1n1/licenses/
    install -Dm644 LICENSE -t $out/share/doc/m1n1/licenses/

    runHook postInstall
  '';

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeCheckInputs = with python3Packages; [
    pytest
  ];

  checkInputs = with python3Packages; [
    construct
    pyserial
  ];

  checkPhase = ''
    runHook preCheck

    pytest

    runHook postCheck
  '';

  passthru = {
    updateScript = nix-update-script { };
    inherit rustPlatform rustPackages;
  };

  meta = {
    description = "Bootloader to bridge the Apple (XNU) boot to Linux boot";
    longDescription = ''
      m1n1 is the bootloader developed by the Asahi Linux project to
      bridge the Apple (XNU) boot ecosystem to the Linux boot ecosystem.

      What it does:

      - Initializes hardware
      - Puts up a pretty Nix logo
      - Loads embedded (appended) payloads, which can be:
         - Device Trees (FDTs), with automatic selection based on the platform
         - Initramfs images (compressed CPIO archives)
         - Kernel images in Linux ARM64 boot format (optionally compressed)
         - Configuration statements

      The default Nix logo can be disabled by setting the `customLogo`
      argument to `null` or can be replaced by setting `customLogo` to
      a path to the desired image file which will be resized by
      ImageMagick to the correct sizes.
    '';
    homepage = "https://github.com/AsahiLinux/m1n1";
    changelog = "https://github.com/AsahiLinux/m1n1/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      # m1n1 embeds several libraries, all of which cannot be
      # unvendored easily.

      # m1n1
      gpl2Plus
      # minlzma: MIT
      # musl-libc: MIT
      # libfdt: dual BSD2 and GPL-2-or-later
      # tinf: zlib
      # arm-trusted-firmware: BSD3
      # dlmalloc: CC0
      # PDCLib: CC0
      # Source Code Pro: OFL1.1
      # dwc3: BSD3 and GPL-2-or-later
      mit
      cc0
      ofl
      zlib
      bsd2
      bsd3
      asl20
    ];
    maintainers = with lib.maintainers; [
      flokli
      sempiternal-aurora
    ];
    teams = [ lib.teams.asahi ];
    platforms = [ "aarch64-linux" ];
  };
})
