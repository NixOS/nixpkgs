# The kernel the Rewind VM boots: upstream Linux with the Rewind platform
# patches and Kconfig fragment that the rewindvm source carries in
# guest/linux, merged over x86_64_defconfig.
#
# A plain derivation rather than buildLinux: buildLinux is shaped around
# distribution configs with thousands of modules, and the guest kernel has
# no modules at all.
#
# `out` holds vmlinux without DWARF, which the VM boots and gdb reads the
# symbol table of, next to System.map, the final .config and the kernel's
# gdb scripts. `debug` holds the DWARF of vmlinux by build ID, which only
# `rewind gdb` needs.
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

  # The rewindvm source, for guest/linux.
  rewindvmSrc,

  # A Kconfig fragment merged after guest/linux/config. The fragment cannot
  # change a symbol that guest/linux/config sets: the configure phase fails
  # on any line of the two fragments that does not come out as written.
  extraConfig ? "",
}:

let
  guestDir = "${rewindvmSrc}/guest/linux";

  # The extra fragment ends with a newline, so that the check of the
  # configure phase reads the last line of the fragment too.
  fragments = [
    "${guestDir}/config"
  ]
  ++ lib.optional (extraConfig != "") (
    writeText "rewindvm-extra-config" (
      if lib.hasSuffix "\n" extraConfig then extraConfig else extraConfig + "\n"
    )
  );

  patches = map (name: "${guestDir}/${name}") [
    # The Rewind hypervisor platform
    "rewind-guest.patch"
    # rewind.dirents=N: directories listed in the order of a SipHash of
    # each name keyed by N, as an ext4 made with another hash seed would
    "rewind-dirents.patch"
    # Read and write records, appended to a buffer the monitor drains
    "rewind-io.patch"
    # x87 and SSE marked in use in the init state and in every save, so
    # every kind of core saves the same bytes
    "rewind-xstate.patch"
    # A TLB flush where a write fault makes a page writable, so every kind
    # of core takes the same page faults
    "rewind-tlb.patch"
    # A record, and so an exit, at every context switch
    "rewind-switch.patch"
    # The trace events' formats left as compiled rather than rewritten at
    # boot, which took more than half of a short run's guest time
    "rewind-trace.patch"
    # The file events' path lock taken only by the system calls that
    # report a file event
    "rewind-path-lock.patch"
    # For `rewind time`: why a thread left the CPU, and a wake record for
    # every wakeup
    "rewind-time.patch"
    # rewind.cpus=N in /proc/cpuinfo and the CPU lists of sysfs
    "rewind-cpus.patch"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rewindvm-guest-kernel";

  # The series the patches in guest/linux are written against. nixpkgs
  # dropped linux_7_2 when the series reached its end of life, so the
  # tarball is fetched here; the guest only ever runs the jobs the user
  # gives the VM. Move to another series only together with a rewindvm
  # release whose patches target that series.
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

  # The kernel's own Makefiles hardcode /bin/pwd and friends.
  postPatch = ''
    patchShebangs scripts
  '';

  env = {
    # A fixed build identity, so the kernel's version banner does not
    # change between otherwise identical builds.
    KBUILD_BUILD_USER = "rewind";
    KBUILD_BUILD_HOST = "rewind";
    KBUILD_BUILD_TIMESTAMP = "1970-01-01";

    # A run's id hashes vmlinux, so vmlinux must not change with the
    # output path of this derivation, which moves with any change to the
    # text of this file. stdenv has the linker add `$out/lib` to the run
    # path of what the linker links, and the kernel links the vDSO images
    # as shared objects and keeps them inside vmlinux: NIX_NO_SELF_RPATH
    # leaves the run path out. stdenv also seeds the compiler's random
    # names with the start of the output path's hash, and GCC writes the
    # flag into the DWARF, which the build IDs are hashes of:
    # NIX_OUTPATH_USED_AS_RANDOM_SEED gives the seed a fixed name instead.
    NIX_NO_SELF_RPATH = "1";
    NIX_OUTPATH_USED_AS_RANDOM_SEED = "rewind-guest-kernel";

    # zstd compiles some functions with `target("bmi2")`. In such a
    # function, GCC reads the stack protector canary at `%gs:0x28`, not at
    # the global `__stack_chk_guard` that a kernel without SMP uses. The
    # GS base of the guest is 0, so each call of such a function causes an
    # oops. `DYNAMIC_BMI2=0` removes these functions.
    #
    # The cause is GCC PR target/128960, which GCC 16.2.0 has. The flag
    # can go once stdenv's GCC carries the fix.
    KCFLAGS = "-DDYNAMIC_BMI2=0";
  };

  configurePhase = ''
    runHook preConfigure

    make x86_64_defconfig
    scripts/kconfig/merge_config.sh -m .config ${lib.escapeShellArgs fragments}
    make olddefconfig

    # merge_config warns and carries on when a symbol does not take. A
    # symbol that did not take would mean a kernel that behaves otherwise
    # than rewind expects, so every symbol the fragments set must come out
    # exactly as written. merge_config also skips a line merge_config
    # cannot read, such as an indented one, so such a line fails too.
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

    # No flag the compiler and linker wrappers add may name an output
    # path (see `env` above). The seed stdenv gives the compiler is the
    # first ten characters of the path's last part, so those characters
    # are what to look for.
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

  # vmlinux goes in whole: the separateDebugInfo hook moves the DWARF of
  # vmlinux to `debug` in the fixup phase, and the strip after the hook,
  # told about vmlinux by stripDebugList, leaves the symbol table.
  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp .config System.map vmlinux $out/

    # The gdb scripts are the Python files in scripts/gdb, some of them
    # generated, next to the build's own files there.
    (cd scripts/gdb && find . -name '*.py' -exec install -D -m 444 {} $out/scripts/gdb/{} \;)
    cp -L vmlinux-gdb.py $out/vmlinux-gdb.py

    runHook postInstall
  '';
  stripDebugList = [ "vmlinux" ];

  postFixup = ''
    # vmlinux, the vDSO images inside vmlinux included, must name no store
    # path and nothing under the build directory, so that only a change to
    # the kernel moves a run's id.
    for path in "$NIX_STORE/" "$NIX_BUILD_TOP/"; do
      if grep -a -q -F "$path" $out/vmlinux; then
        echo "vmlinux holds a path under $path:" >&2
        strings -a $out/vmlinux | grep -F "$path" >&2
        exit 1
      fi
    done

    # The separateDebugInfo hook's source overlay holds the files that
    # differ from the tarball, for gdb to show as built. The hook finds
    # them by checksum, so the hook misses the files the patches add and
    # takes in the scripts patchShebangs changed, which would make `debug`
    # depend on perl and python. The overlay is made of the files the
    # patches touch instead.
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
