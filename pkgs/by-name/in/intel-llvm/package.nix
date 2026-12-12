{
  callPackage,
  newScope,
  wrapCCWith,
  symlinkJoin,
  overrideCC,
  lib,
  fetchFromGitHub,
  fetchpatch,
  applyPatches,
  writeShellApplication,
  nix,
  nix-update,
  nix-prefetch-github,
  curl,
  jq,
  onedpl,
}:
let
  # This derivation uses makeScope to help with overriding.
  #
  # To override the source and other basics:
  #  pkgs.intel-llvm.overrideScope (final: prev: {
  #    version = ..;
  #    src = ..;
  #    # If setting src, you'll probably also want to set this.
  #    commitDate = ..;
  #  })
  #
  # To override something inside unified-runtime:
  #  pkgs.intel-llvm.overrideScope (final: prev: {
  #    make-unified-runtime = args: (prev.make-unified-runtime args)
  #      .override { .. }
  #      .overrideAttrs { .. }
  #  })
  #
  # Note that this package does not support cross-compilation at the moment.
  #
  # TODO: Support cross
  #  The easiest path for this will likely be to use standalone packaging,
  #  and use the existing LLVM derivation with overrides. Though that won't
  #  be very workable until upstream support for standalone improves,
  #  see https://github.com/intel/llvm/issues/21877 for that.
  #
  #  Due to the multi-stage build, at several times during compilation
  #  the package runs binaries that were just compiled, and for cross these
  #  would need to be compiled for the host and not target platform,
  #  which is non-trivial to configure.
  scope = lib.makeScope newScope (self: {
    # == Parameters for overriding ==

    llvmMajorVersion = "23";

    version = "7.2.0";

    src = fetchFromGitHub {
      owner = "intel";
      repo = "llvm";
      tag = "v${self.version}";
      hash = "sha256-3xhZL+iu68B/kUQ0I0EdVCaqcLlqYK3P0CrJz8X8d8A=";
    };

    # The commit date of the release tag above, kept in sync by `updateScript`.
    # If you override src, you'll probably also want to override this,
    # as some packages check for this date to decide what features the compiler supports.
    commitDate = "20261014";

    vc-intrinsics-src = applyPatches {
      src = fetchFromGitHub {
        owner = "intel";
        repo = "vc-intrinsics";
        # See LLVMGenXIntrinsics_GIT_TAG in llvm/lib/SYCLLowerIR/CMakeLists.txt
        rev = "4fc83e12979096db72c129bd432238d5ca397e4d";
        hash = "sha256-2vPGb2phD351DNADFA/oRdnylxc0DBEq2YLk6cszu10=";
      };
      patches = [
        # Breaks a CMake dependency cycle with LLVM_LINK_LLVM_DYLIB.
        # Remove once intel-llvm pins vc-intrinsics 0c3296b or later.
        (fetchpatch {
          url = "https://github.com/intel/vc-intrinsics/commit/0c3296b5fe7ab5a8392197478d0bbd35649dc924.patch";
          hash = "sha256-DUrpV+rnyn2RoonGcVryzvhqVm7Mp35CpcjTwQpgaGo=";
        })
      ];
    };

    # ===============================

    make-unified-runtime =
      {
        levelZeroSupport,
        cudaSupport,
        rocmSupport,
        rocmGpuTargets,
        nativeCpuSupport,
      }:
      callPackage ./unified-runtime.nix {
        intel-llvm-src = self.src;
        inherit
          levelZeroSupport
          cudaSupport
          rocmSupport
          rocmGpuTargets
          nativeCpuSupport
          ;
        # This could theoretically be disabled if you for some reason
        # didn't want to build the backend, however OpenCL will get
        # pulled in as a dependency either way so there is little point.
        openclSupport = true;
      };

    unwrapped = callPackage ./unwrapped.nix {
      inherit (self)
        llvmMajorVersion
        src
        version
        commitDate
        vc-intrinsics-src
        make-unified-runtime
        ;
    };

    wrapper = wrapCCWith {
      cc = self.unwrapped;
      # This is needed for tools like clang-scan-deps to find headers.
      # The build commands here are the same as the vanilla LLVM derivation.
      extraBuildCommands = ''
        rsrc="$out/resource-root"
        mkdir "$rsrc"
        echo "-resource-dir=$rsrc" >> $out/nix-support/cc-cflags
        ln -s "${lib.getLib self.unwrapped}/lib/clang/${self.llvmMajorVersion}/include" "$rsrc"
        ln -s "${lib.getLib self.unwrapped}/lib/clang/${self.llvmMajorVersion}/lib" "$rsrc"
        # C++ only. stl_wrappers #include_next <cstdlib> and others, so that
        # directory has to come before libstdc++. The rest of dev/include stays
        # after it, or llvm/ and clang/ would be searched ahead of buildInputs.
        # sycl/detail/cl.h includes <CL/cl.h>.
        prior=$(mktemp)
        cat $out/nix-support/libcxx-cxxflags > "$prior"
        {
          include -cxx-isystem "${self.unwrapped.dev}/include/sycl/stl_wrappers"
          cat "$prior"
        } > $out/nix-support/libcxx-cxxflags
        rm "$prior"
        include -cxx-isystem "${self.unwrapped.dev}/include" >> $out/nix-support/libcxx-cxxflags
        include -cxx-isystem "${self.unwrapped.opencl-headers}/include" >> $out/nix-support/libcxx-cxxflags
      ''
      + (lib.concatStrings (
        lib.mapAttrsToList (k: v: ''
          echo "export ${k}=${v}" >> $out/nix-support/setup-hook
        '') self.unwrapped.unified-runtime.setupVars
      ))

      + (lib.optionalString (self.unwrapped.unified-runtime.setupVars ? CUDA_PATH) ''
        # SYCL CUDA runtime libs (e.g. libonemath_blas_cublas.so) carry DT_NEEDED: libcuda.so.1.
        # GNU ld resolves transitive DT_NEEDED via -rpath-link, not -L; point it at the stubs.
        echo "-rpath-link,${self.unwrapped.unified-runtime.setupVars.CUDA_PATH}/lib/stubs" >> $out/nix-support/cc-ldflags
        # The SYCL CUDA backend discovers libdevice by finding ptxas in PATH.
        echo "export PATH=${self.unwrapped.unified-runtime.setupVars.CUDA_PATH}/bin''${PATH:+:$PATH}" >> $out/nix-support/setup-hook
      '');

      extraPackages =
        # SYCL runtime for stdenv. The headers are on libcxx-cxxflags above.
        [ self.unwrapped.dev ] # TODO: This needs to be from targetPackages once the package gets cross support
        # OpenCL and such need to be passed through
        ++ self.unwrapped.propagatedBuildInputs;
    };

    clang-tools-wrapper = callPackage ./clang-tools.nix {
      inherit (self) unwrapped wrapper;
    };

    # We merge everything into one by default to avoid issues with path-lookup.
    # intel-llvm provides the SYCL library, so unlike regular LLVM libraries,
    # its libraries are equally important as the compiler itself.
    # Splitting is nonetheless important, as otherwise the binaries go over the Hydra limit.
    merged = symlinkJoin {
      inherit (self.unwrapped) pname version meta;

      strictDeps = true;
      __structuredAttrs = true;

      paths = with self; [
        # Order is important, we want files from the wrappers to take precedence
        wrapper
        clang-tools-wrapper

        unwrapped.out
        unwrapped.dev
        unwrapped.lib
      ];

      passthru = self.unwrapped.passthru // {
        inherit (self) stdenv unwrapped vc-intrinsics-src;

        updateScript = lib.getExe (writeShellApplication {
          name = "update-intel-llvm";
          runtimeInputs = [
            nix
            nix-update
            nix-prefetch-github
            curl
            jq
          ];
          text = builtins.readFile ./update.sh;
        });

        tests =
          callPackage ./tests.nix {
            inherit (self) stdenv;
            inherit (self.unwrapped.unified-runtime) backends;
          }
          // {
            inherit onedpl;
          };

        overrideScope = newF: (self.overrideScope newF).merged;
      };
    };
    stdenv = overrideCC self.unwrapped.baseLlvm.stdenv self.merged;
  });
in
scope.merged
