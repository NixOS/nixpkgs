# Guest kernel: Linux with the patches and Kconfig fragment from guest/linux
# in the rewindvm source.
{
  lib,
  stdenv,
  fetchurl,
  writeText,
  buildPackages,
  bc,
  bison,
  elfutils,
  flex,
  hexdump,
  openssl,
  perl,
  python3,
  zstd,

  rewindvmSrc,

  # Kconfig fragment merged after guest/linux/config.
  extraConfig ? "",
}:

let
  guestDir = "${rewindvmSrc}/guest/linux";

  # The check in configurePhase reads the fragments line by line, so the
  # extra fragment must end with a newline.
  fragments = [
    "${guestDir}/config"
  ]
  ++ lib.optional (extraConfig != "") (
    writeText "rewindvm-extra-config" (
      if lib.hasSuffix "\n" extraConfig then extraConfig else extraConfig + "\n"
    )
  );

  patches = map (name: "${guestDir}/${name}") [
    "rewind-guest.patch"
    "rewind-dirents.patch"
    "rewind-io.patch"
    "rewind-xstate.patch"
    "rewind-tlb.patch"
    "rewind-switch.patch"
    "rewind-trace.patch"
    "rewind-path-lock.patch"
    "rewind-time.patch"
    "rewind-cpus.patch"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rewindvm-guest-kernel";

  # The patches in guest/linux target 7.2, which nixpkgs removed at its
  # end of life.
  version = "7.2.8";

  src = fetchurl {
    url = "mirror://kernel/linux/kernel/v${lib.versions.major finalAttrs.version}.x/linux-${finalAttrs.version}.tar.xz";
    hash = "sha256-EujVqXPRrXxaXGmILkAisTHtcV23AD/c12Dd+MPlGUE=";
  };

  inherit patches;

  separateDebugInfo = true;

  strictDeps = true;
  depsBuildBuild = [ buildPackages.stdenv.cc ];
  nativeBuildInputs = [
    bc
    bison
    elfutils
    flex
    hexdump
    openssl
    perl
    python3
    zstd
  ];

  postPatch = ''
    patchShebangs scripts
  '';

  env = {
    KBUILD_BUILD_USER = "rewind";
    KBUILD_BUILD_HOST = "rewind";
    KBUILD_BUILD_TIMESTAMP = "1970-01-01";

    # vmlinux must not change with the output path. stdenv adds $out/lib
    # to the rpath of the vDSO images and seeds -frandom-seed from $out,
    # which GCC records in the DWARF.
    NIX_NO_SELF_RPATH = "1";
    NIX_OUTPATH_USED_AS_RANDOM_SEED = "rewind-guest-kernel";

    # GCC PR target/128960: functions with target("bmi2") read the stack
    # canary from %gs:0x28 and oops in the guest. Remove with a fixed GCC.
    KCFLAGS = "-DDYNAMIC_BMI2=0";
  };

  configurePhase = ''
    runHook preConfigure

    make x86_64_defconfig
    scripts/kconfig/merge_config.sh -m .config ${lib.escapeShellArgs fragments}
    make olddefconfig

    # merge_config only warns when a symbol does not take or a line does
    # not parse. Fail instead.
    failed=0
    while IFS= read -r line; do
      case "$line" in
        CONFIG_*=*)
          grep -qxF "$line" .config || { echo "config did not take: $line"; failed=1; } ;;
        "# CONFIG_"*" is not set")
          sym=''${line#\# }; sym=''${sym%% *}
          if grep -q "^$sym=" .config; then echo "config did not take: $line"; failed=1; fi ;;
        "" | "#"*) ;;
        *)
          echo "not a Kconfig line: $line"; failed=1 ;;
      esac
    done < <(cat ${lib.escapeShellArgs fragments})
    [ "$failed" = 0 ]

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    # No wrapper flag may name an output path (see env). The random seed
    # is the first ten characters of the store path's name.
    for output in $outputs; do
      path=''${!output}
      name=''${path##*/}
      if env | grep -E '^NIX_[A-Za-z0-9_]*FLAGS' | grep -F "''${name:0:10}"; then
        echo "a flag of the compiler's or the linker's wrapper names the output $output" >&2
        exit 1
      fi
    done

    make -j$NIX_BUILD_CORES vmlinux scripts_gdb

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp .config System.map vmlinux $out/

    (cd scripts/gdb && find . -name '*.py' -exec install -D -m 444 {} $out/scripts/gdb/{} \;)
    cp -L vmlinux-gdb.py $out/vmlinux-gdb.py

    runHook postInstall
  '';
  stripDebugList = [ "vmlinux" ];

  postFixup = ''
    # vmlinux must name no store path and no build directory.
    for path in "$NIX_STORE/" "$NIX_BUILD_TOP/"; do
      if grep -a -q -F "$path" $out/vmlinux; then
        echo "vmlinux holds a path under $path:" >&2
        strings -a $out/vmlinux | grep -F "$path" >&2
        exit 1
      fi
    done

    # The separateDebugInfo hook fills the source overlay by checksum
    # against the tarball. That misses files the patches add and picks up
    # the scripts patchShebangs changed, which makes debug depend on perl
    # and python. Use the files the patches touch instead.
    overlay=$debug/src/overlay/$sourceRoot
    rm -rf "$overlay"
    sed -n 's|^+++ b/||p' ${lib.escapeShellArgs patches} | cut -f1 | sort -u |
      while read -r file; do
        install -D -m 444 "$file" "$overlay/$file"
      done
  '';

  meta = {
    description = "Linux kernel for the Rewind VM guest";
    homepage = "https://rewindvm.dev/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      fzakaria
      kiara
    ];
    platforms = [ "x86_64-linux" ];
  };
})
