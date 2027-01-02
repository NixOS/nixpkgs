# Define the list of system with their properties.
#
# See https://clang.llvm.org/docs/CrossCompilation.html and
# http://llvm.org/docs/doxygen/html/Triple_8cpp_source.html especially
# Triple::normalize. Parsing should essentially act as a more conservative
# version of that last function.
#
# Most of the types below come in "open" and "closed" pairs. The open ones
# specify what information we need to know about systems in general, and the
# closed ones are sub-types representing the whitelist of systems we support in
# practice.
#
# Code in the remainder of nixpkgs shouldn't rely on the closed ones in
# e.g. exhaustive cases. Its more a sanity check to make sure nobody defines
# systems that overlap with existing ones and won't notice something amiss.
#
{ lib }:

let
  inherit (import ../meta-types.nix { inherit lib; })
    enum
    ;
  inherit (lib)
    all
    any
    attrValues
    elem
    elemAt
    hasPrefix
    head
    id
    length
    mapAttrs
    optionalString
    splitString
    versionAtLeast
    ;

  inherit (lib.strings) match;

  inherit (lib.systems.inspect.predicates)
    isAarch32
    isBigEndian
    isDarwin
    isLinux
    isPower64
    isWindows
    isCygwin
    ;

  setTypes =
    type:
    if type ? verify then
      let
        inherit (type) verify;
      in
      mapAttrs (
        name: value:
        assert verify value;
        { inherit name; } // value
      )
    else
      mapAttrs (name: value: { inherit name; } // value);

  # gnu-config will ignore the portion of a triple matching the
  # regex `e?abi.*$` when determining the validity of a triple.  In
  # other words, `i386-linuxabichickenlips` is a valid triple.
  removeAbiSuffix =
    x:
    let
      found = match "(.*)e?abi.*" x;
    in
    if found == null then x else head found;

in

rec {

  ################################################################################
  types.openSignificantByte = {
    name = "significant-byte";
    description = "Endianness";
  };

  types.significantByte = enum (attrValues significantBytes);

  significantBytes = setTypes types.openSignificantByte {
    bigEndian = { };
    littleEndian = { };
  };

  ################################################################################

  # Reasonable power of 2
  types.bitWidth = enum [
    8
    16
    32
    64
    128
  ];

  ################################################################################

  types.openCpuType = {
    name = "cpu-type";
    description = "instruction set architecture name and information";
    verify =
      let
        verifyBitWidth = types.bitWidth.verify;
        verifySignificantByte = types.significantByte.verify;
      in
      v:
      verifyBitWidth v.bits
      && (if 8 < v.bits then verifySignificantByte v.significantByte else !(v ? significantByte));
  };

  types.cpuType = enum (attrValues cpuTypes);

  cpuTypes =
    let
      inherit (significantBytes) littleEndian bigEndian;
    in
    setTypes types.openCpuType {
      arm = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
      };
      armv5tel = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "5";
        arch = "armv5t";
      };
      armv6m = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "6";
        arch = "armv6-m";
      };
      armv6l = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "6";
        arch = "armv6";
      };
      armv7a = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "7";
        arch = "armv7-a";
      };
      armv7r = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "7";
        arch = "armv7-r";
      };
      armv7m = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "7";
        arch = "armv7-m";
      };
      armv7l = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "7";
        arch = "armv7";
      };
      armv8a = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "8";
        arch = "armv8-a";
      };
      armv8r = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "8";
        arch = "armv8-a";
      };
      armv8m = {
        bits = 32;
        significantByte = littleEndian;
        family = "arm";
        version = "8";
        arch = "armv8-m";
      };
      aarch64 = {
        bits = 64;
        significantByte = littleEndian;
        family = "arm";
        version = "8";
        arch = "armv8-a";
      };
      arm64ec = {
        bits = 64;
        significantByte = littleEndian;
        family = "arm"; # Per https://learn.microsoft.com/en-us/windows/arm/arm64ec, Windows treats ARM64EC as x86_64.
        version = "8";
        arch = "armv8-a";
        subArch = "arm64ec";
      };
      aarch64_be = {
        bits = 64;
        significantByte = bigEndian;
        family = "arm";
        version = "8";
        arch = "armv8-a";
      };

      i386 = {
        bits = 32;
        significantByte = littleEndian;
        family = "x86";
        arch = "i386";
      };
      i486 = {
        bits = 32;
        significantByte = littleEndian;
        family = "x86";
        arch = "i486";
      };
      i586 = {
        bits = 32;
        significantByte = littleEndian;
        family = "x86";
        arch = "i586";
      };
      i686 = {
        bits = 32;
        significantByte = littleEndian;
        family = "x86";
        arch = "i686";
      };
      x86_64 = {
        bits = 64;
        significantByte = littleEndian;
        family = "x86";
        arch = "x86-64";
      };

      microblaze = {
        bits = 32;
        significantByte = bigEndian;
        family = "microblaze";
      };
      microblazeel = {
        bits = 32;
        significantByte = littleEndian;
        family = "microblaze";
      };

      mips = {
        bits = 32;
        significantByte = bigEndian;
        family = "mips";
      };
      mipsel = {
        bits = 32;
        significantByte = littleEndian;
        family = "mips";
      };
      mips64 = {
        bits = 64;
        significantByte = bigEndian;
        family = "mips";
      };
      mips64el = {
        bits = 64;
        significantByte = littleEndian;
        family = "mips";
      };

      mmix = {
        bits = 64;
        significantByte = bigEndian;
        family = "mmix";
      };

      m68k = {
        bits = 32;
        significantByte = bigEndian;
        family = "m68k";
      };

      sh4 = {
        bits = 32;
        significantByte = littleEndian;
        family = "sh";
      };

      powerpc = {
        bits = 32;
        significantByte = bigEndian;
        family = "power";
      };
      powerpc64 = {
        bits = 64;
        significantByte = bigEndian;
        family = "power";
      };
      powerpc64le = {
        bits = 64;
        significantByte = littleEndian;
        family = "power";
      };
      powerpcle = {
        bits = 32;
        significantByte = littleEndian;
        family = "power";
      };

      riscv32 = {
        bits = 32;
        significantByte = littleEndian;
        family = "riscv";
      };
      riscv64 = {
        bits = 64;
        significantByte = littleEndian;
        family = "riscv";
      };

      s390 = {
        bits = 32;
        significantByte = bigEndian;
        family = "s390";
      };
      s390x = {
        bits = 64;
        significantByte = bigEndian;
        family = "s390";
      };

      sparc = {
        bits = 32;
        significantByte = bigEndian;
        family = "sparc";
      };
      sparc64 = {
        bits = 64;
        significantByte = bigEndian;
        family = "sparc";
      };

      xtensa = {
        bits = 32;
        significantByte = littleEndian;
        family = "xtensa";
      };

      wasm32 = {
        bits = 32;
        significantByte = littleEndian;
        family = "wasm";
      };
      wasm64 = {
        bits = 64;
        significantByte = littleEndian;
        family = "wasm";
      };

      alpha = {
        bits = 64;
        significantByte = littleEndian;
        family = "alpha";
      };

      rx = {
        bits = 32;
        significantByte = littleEndian;
        family = "rx";
      };
      msp430 = {
        bits = 16;
        significantByte = littleEndian;
        family = "msp430";
      };
      avr = {
        bits = 8;
        family = "avr";
      };

      vc4 = {
        bits = 32;
        significantByte = littleEndian;
        family = "vc4";
      };

      or1k = {
        bits = 32;
        significantByte = bigEndian;
        family = "or1k";
      };

      arc = {
        bits = 32;
        significantByte = littleEndian;
        family = "arc";
      };

      loongarch64 = {
        bits = 64;
        significantByte = littleEndian;
        family = "loongarch";
      };

      javascript = {
        bits = 32;
        significantByte = littleEndian;
        family = "javascript";
      };
    }
    // {
      # aliases
      # Apple architecture name, as used by `darwinArch`; required by
      # LLVM ≥ 20.
      arm64 = cpuTypes.aarch64;
    };

  # GNU build systems assume that older NetBSD architectures are using a.out.
  gnuNetBSDDefaultExecFormat =
    cpu:
    if
      cpu.bits == 32
      && (cpu.family == "arm" || cpu.family == "sparc" || cpu.family == "m68k" || cpu.family == "x86")
    then
      execFormats.aout
    else
      execFormats.elf;

  # Determine when two CPUs are compatible with each other. That is,
  # can code built for system B run on system A? For that to happen,
  # the programs that system B accepts must be a subset of the
  # programs that system A accepts.
  #
  # We have the following properties of the compatibility relation,
  # which must be preserved when adding compatibility information for
  # additional CPUs.
  # - (reflexivity)
  #   Every CPU is compatible with itself.
  # - (transitivity)
  #   If A is compatible with B and B is compatible with C then A is compatible with C.
  #
  # Note: Since 22.11 the archs of a mode switching CPU are no longer considered
  # pairwise compatible. Mode switching implies that binaries built for A
  # and B respectively can't be executed at the same time.
  isCompatible =
    with cpuTypes;
    a: b:
    b == a
    || any id [
      # x86
      (b == i386 && isCompatible a i486)
      (b == i486 && isCompatible a i586)
      (b == i586 && isCompatible a i686)

      # XXX: Not true in some cases. Like in WSL mode.
      (b == i686 && isCompatible a x86_64)

      # ARMv4
      (b == arm && isCompatible a armv5tel)

      # ARMv5
      (b == armv5tel && isCompatible a armv6l)

      # ARMv6
      (b == armv6m && isCompatible a armv6l)
      (b == armv6l && isCompatible a armv7l)

      # ARMv7
      (b == armv7l && isCompatible a armv7a)
      (b == armv7l && isCompatible a armv7r)
      (b == armv7m && isCompatible a armv7a)
      (b == armv7m && isCompatible a armv7r)

      # ARMv8
      (b == armv8a && isCompatible a aarch64)

      # PowerPC
      (b == powerpc && isCompatible a powerpc64)
      (b == powerpcle && isCompatible a powerpc64le)

      # MIPS
      (b == mips && isCompatible a mips64)
      (b == mipsel && isCompatible a mips64el)

      # SPARC
      (b == sparc && isCompatible a sparc64)
    ];

  ################################################################################

  types.openVendor = {
    name = "vendor";
    description = "vendor for the platform";
  };

  types.vendor = enum (attrValues vendors);

  vendors = setTypes types.openVendor {
    apple = { };
    pc = { };
    knuth = { };
    esp = { };
    # Actually matters, unlocking some MinGW-w64-specific options in GCC. See
    # bottom of https://sourceforge.net/p/mingw-w64/wiki2/Unicode%20apps/
    w64 = { };
    none = { };
    unknown = { };
  };

  ################################################################################

  types.openExecFormat = {
    name = "exec-format";
    description = "executable container used by the kernel";
  };
  types.execFormat = enum (attrValues execFormats);

  execFormats = setTypes types.openExecFormat {
    aout = { }; # a.out
    elf = { };
    macho = { };
    pe = { };
    wasm = { };
    unknown = { };
  };

  ################################################################################

  types.openKernelFamily = {
    name = "exec-format";
    description = "executable container used by the kernel";
  };

  types.kernelFamily = enum (attrValues kernelFamilies);

  kernelFamilies = setTypes types.openKernelFamily {
    bsd = { };
    darwin = { };
  };

  ################################################################################

  types.openKernel = {
    name = "open-kernel";
    description = "kernel name and information";
    verify =
      let
        verifyExecFormat = types.execFormat.verify;
        verifyKernelFamily = types.kernelFamily.verify;
      in
      v: verifyExecFormat v.execFormat && all verifyKernelFamily (attrValues v.families);
  };

  types.kernel = enum (attrValues kernels);

  kernels =
    let
      inherit (execFormats)
        elf
        pe
        wasm
        unknown
        macho
        ;
      inherit (kernelFamilies) bsd darwin;
    in
    setTypes types.openKernel {
      # TODO(@Ericson2314): Don't want to mass-rebuild yet to keeping 'darwin' as
      # the normalized name for macOS.
      macos = {
        execFormat = macho;
        families = { inherit darwin; };
        name = "darwin";
      };
      ios = {
        execFormat = macho;
        families = { inherit darwin; };
      };
      freebsd = {
        execFormat = elf;
        families = { inherit bsd; };
        name = "freebsd";
      };
      linux = {
        execFormat = elf;
        families = { };
      };
      netbsd = {
        execFormat = elf;
        families = { inherit bsd; };
      };
      none = {
        execFormat = unknown;
        families = { };
      };
      openbsd = {
        execFormat = elf;
        families = { inherit bsd; };
      };
      solaris = {
        execFormat = elf;
        families = { };
      };
      wasip1 = {
        execFormat = wasm;
        families = { };
      };
      redox = {
        execFormat = elf;
        families = { };
      };
      windows = {
        execFormat = pe;
        families = { };
      };
      cygwin = {
        execFormat = pe;
        families = { };
      };
      ghcjs = {
        execFormat = unknown;
        families = { };
      };
      genode = {
        execFormat = elf;
        families = { };
      };
      mmixware = {
        execFormat = unknown;
        families = { };
      };
      uefi = {
        execFormat = pe;
        families = { };
      };
    }
    // {
      # aliases
      # 'darwin' is the kernel for all of them. We choose macOS by default.
      darwin = kernels.macos;
      watchos = kernels.ios;
      tvos = kernels.ios;
      wasi = kernels.wasip1;
      win32 = kernels.windows;
    };

  ################################################################################

  types.openAbi = {
    name = "abi";
    description = "binary interface for compiled code and syscalls";
  };

  types.abi = enum (attrValues abis);

  abis = setTypes types.openAbi {
    msvc = { };

    # Note: eabi is specific to ARM and PowerPC.
    # On PowerPC, this corresponds to PPCEABI.
    # On ARM, this corresponds to ARMEABI.
    eabi = {
      float = "soft";
      eabi = true;
    };
    eabihf = {
      float = "hard";
      eabi = true;
    };

    # Other architectures should use ELF in embedded situations.
    elf = { };

    androideabi = {
      eabi = true;
    };
    android = {
      assertions = [
        {
          assertion = platform: !platform.isAarch32;
          message = ''
            The "android" ABI is not for 32-bit ARM. Use "androideabi" instead.
          '';
        }
      ];
    };

    gnueabi = {
      float = "soft";
      eabi = true;
    };
    gnueabihf = {
      float = "hard";
      eabi = true;
    };
    gnu = {
      assertions = [
        {
          assertion = platform: !platform.isAarch32;
          message = ''
            The "gnu" ABI is ambiguous on 32-bit ARM. Use "gnueabi" or "gnueabihf" instead.
          '';
        }
        {
          assertion = platform: !(platform.isPower64 && platform.isBigEndian);
          message = ''
            The "gnu" ABI is ambiguous on big-endian 64-bit PowerPC. Use "gnuabielfv2" or "gnuabielfv1" instead.
          '';
        }
      ];
    };
    gnuabi64 = {
      abi = "64";
    };
    muslabi64 = {
      abi = "64";
    };

    # NOTE: abi=n32 requires a 64-bit MIPS chip!  That is not a typo.
    # It is basically the 64-bit abi with 32-bit pointers.  Details:
    # https://www.linux-mips.org/pub/linux/mips/doc/ABI/MIPS-N32-ABI-Handbook.pdf
    gnuabin32 = {
      abi = "n32";
    };
    muslabin32 = {
      abi = "n32";
    };

    gnuabielfv2 = {
      abi = "elfv2";
    };
    gnuabielfv1 = {
      abi = "elfv1";
    };

    musleabi = {
      float = "soft";
      eabi = true;
    };
    musleabihf = {
      float = "hard";
      eabi = true;
    };
    musl = { };

    picolibc = { };

    uclibceabi = {
      float = "soft";
      eabi = true;
    };
    uclibceabihf = {
      float = "hard";
      eabi = true;
    };
    uclibc = { };

    unknown = { };
  };

  ################################################################################

  types.parsedPlatform = {
    name = "system";
    description = "fully parsed representation of llvm- or nix-style platform tuple";
    verify =
      let
        verifyCpu = types.cpuType.verify;
        verifyVendor = types.vendor.verify;
        verifyKernel = types.kernel.verify;
        verifyAbi = types.abi.verify;
      in
      {
        cpu,
        vendor,
        kernel,
        abi,
      }:
      verifyCpu cpu && verifyVendor vendor && verifyKernel kernel && verifyAbi abi;
  };

  isSystem = v: v._type or null == "system";

  mkSystem =
    let
      inherit (types.parsedPlatform) verify;
    in
    components:
    assert verify components;
    components
    // {
      _type = "system";
    };

  mkSkeletonFromList =
    let
      linuxComponents = [
        "eabi"
        "eabihf"
        "elf"
        "gnu"
      ];
      appleComponents = [
        "redox"
        "mmixware"
        "ghcjs"
        "mingw32"
        "uefi"
      ];
    in
    l:
    {
      "1" =
        let
          firstComponent = head l;
        in
        if firstComponent == "avr" then
          {
            cpu = firstComponent;
            kernel = "none";
            abi = "unknown";
          }
        else
          throw "system string '${lib.concatStringsSep "-" l}' with 1 component is ambiguous";
      "2" = # We only do 2-part hacks for things Nix already supports
        let
          secondComponent = elemAt l 1;
        in
        if secondComponent == "cygwin" then
          mkSkeletonFromList [
            (head l)
            "pc"
            secondComponent
          ]
        # MSVC ought to be the default ABI so this case isn't needed. But then it
        # becomes difficult to handle the gnu* variants for Aarch32 correctly for
        # minGW. So it's easier to make gnu* the default for the MinGW, but
        # hack-in MSVC for the non-MinGW case right here.
        else if secondComponent == "windows" then
          {
            cpu = head l;
            kernel = secondComponent;
            abi = "msvc";
          }
        else if secondComponent == "elf" then
          {
            cpu = head l;
            vendor = "unknown";
            kernel = "none";
            abi = secondComponent;
          }
        else
          {
            cpu = head l;
            kernel = secondComponent;
          };
      "3" =
        let
          secondComponent = elemAt l 1;
          thirdComponent = elemAt l 2;
        in
        # cpu-vendor-abi
        if secondComponent == "esp" then
          {
            cpu = head l;
            vendor = secondComponent;
            kernel = "none";
            abi = thirdComponent;
          }
        # cpu-kernel-environment
        else if secondComponent == "linux" || elem thirdComponent linuxComponents then
          {
            cpu = head l;
            kernel = secondComponent;
            abi = thirdComponent;
            vendor = "unknown";
          }
        # cpu-vendor-os
        else if
          secondComponent == "apple"
          || elem thirdComponent appleComponents
          || hasPrefix "freebsd" thirdComponent
          || hasPrefix "netbsd" thirdComponent
          || hasPrefix "openbsd" thirdComponent
          || hasPrefix "genode" thirdComponent
          || hasPrefix "wasm32" (head l)
        then
          {
            cpu = head l;
            vendor = secondComponent;
            kernel =
              if thirdComponent == "mingw32" then
                "windows" # autotools breaks on -gnu for window
              else
                thirdComponent;
          }
        # lots of tools expect a triplet for Cygwin, even though the vendor is just "pc"
        else if thirdComponent == "cygwin" then
          {
            cpu = head l;
            vendor = secondComponent;
            kernel = thirdComponent;
          }
        else
          throw "system string '${lib.concatStringsSep "-" l}' with 3 components is ambiguous";
      "4" = {
        cpu = head l;
        vendor = elemAt l 1;
        kernel = elemAt l 2;
        abi = elemAt l 3;
      };
    }
    .${toString (length l)}
    or (throw "system string '${lib.concatStringsSep "-" l}' has invalid number of hyphen-separated components");

  # This should revert the job done by config.guess from the gcc compiler.
  # Note: this does _not_ verify that the system is valid
  # `mkSystemFromString` is recommended for external use
  mkSystemFromSkeleton =
    let
      getCpu = name: cpuTypes.${name} or (throw "Unknown CPU type: ${name}");
      getVendor = name: vendors.${name} or (throw "Unknown vendor: ${name}");
      getKernel = name: kernels.${name} or (throw "Unknown kernel: ${name}");
      getAbi = name: abis.${name} or (throw "Unknown ABI: ${name}");
      hasDarwinPrefix = hasPrefix "darwin";
      hasBsdPrefix = hasPrefix "netbsd";
    in
    {
      cpu,
      # Optional, but fallback too complex for here.
      # Inferred below instead.
      vendor ?
        assert false;
        null,
      kernel,
      # Also inferred below
      abi ?
        assert false;
        null,
    }@args:
    let
      parsed = {
        cpu = getCpu args.cpu;
        vendor =
          if args ? vendor then
            getVendor args.vendor
          else if isDarwin parsed then
            vendors.apple
          else if (isWindows parsed || isCygwin parsed) then
            vendors.pc
          else
            vendors.unknown;
        kernel =
          if hasDarwinPrefix args.kernel then
            kernels.darwin
          else if hasBsdPrefix args.kernel then
            kernels.netbsd
          else
            getKernel (removeAbiSuffix args.kernel);
        abi =
          if args ? abi then
            getAbi args.abi
          else if isLinux parsed || isWindows parsed then
            if isAarch32 parsed then
              if versionAtLeast (parsed.cpu.version or "0") "6" then abis.gnueabihf else abis.gnueabi
            # Default ppc64 BE to ELFv1
            else if isPower64 parsed && isBigEndian parsed then
              abis.gnuabielfv1
            else
              abis.gnu
          else
            abis.unknown;
      };

    in
    parsed;

  mkSystemFromString = s: mkSystem (mkSystemFromSkeleton (mkSkeletonFromList (splitString "-" s)));

  kernelName =
    kernel: if kernel ? version then kernel.name + toString kernel.version else kernel.name;

  darwinArch = cpu: if cpu.name == "aarch64" then "arm64" else cpu.name;

  doubleFromSystem =
    {
      cpu,
      kernel,
      abi,
      ...
    }:
    if kernel.families ? darwin then "${cpu.name}-darwin" else "${cpu.name}-${kernelName kernel}";

  tripleFromSystem =
    {
      cpu,
      vendor,
      kernel,
      abi,
      ...
    }@sys:
    assert isSystem sys;
    let
      optExecFormat = optionalString (
        kernel.name == "netbsd" && gnuNetBSDDefaultExecFormat cpu != kernel.execFormat
      ) kernel.execFormat.name;
      optAbi = optionalString (abi != abis.unknown) "-${abi.name}";
      cpuName = if kernel.families ? darwin then darwinArch cpu else cpu.name;
    in
    "${cpuName}-${vendor.name}-${kernelName kernel}${optExecFormat}${optAbi}";

  # This is a function from parsed platforms (like stdenv.hostPlatform.parsed)
  # to parsed platforms.
  mkMuslSystem =
    parsed:
    # The following line guarantees that the output of this function
    # is a well-formed platform with no missing fields.
    (
      x:
      lib.trivial.pipe x [
        (x: removeAttrs x [ "_type" ])
        mkSystem
      ]
    )
      (
        parsed
        // {
          abi =
            {
              gnu = abis.musl;
              gnueabi = abis.musleabi;
              gnueabihf = abis.musleabihf;
              gnuabin32 = abis.muslabin32;
              gnuabi64 = abis.muslabi64;
              gnuabielfv2 = abis.musl;
              gnuabielfv1 = abis.musl;
              # The following entries ensure that this function is idempotent.
              musleabi = abis.musleabi;
              musleabihf = abis.musleabihf;
              muslabin32 = abis.muslabin32;
              muslabi64 = abis.muslabi64;
            }
            .${parsed.abi.name} or abis.musl;
        }
      );

  ################################################################################

}
