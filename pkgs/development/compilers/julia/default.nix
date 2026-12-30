{
  stdenv,
  lib,
  callPackage,
  fetchpatch2,
  gcc14Stdenv,
  gfortran14,
}:

let
  juliaWithPackages = callPackage ../../julia-modules { };

  wrapJulia =
    julia:
    julia.overrideAttrs (
      finalAttrs: oldAttrs: {
        passthru = (oldAttrs.passthru or { }) // {
          bundledDepot = "${finalAttrs.finalPackage}/share/julia";
          withPackages = juliaWithPackages.override { julia = finalAttrs.finalPackage; };
        };
      }
    );

in

{
  julia_110-bin = wrapJulia (
    callPackage (import ./generic-bin.nix {
      version = "1.10.14";
      knownVulnerabilities = [
        "Julia 1.10 vendors outdated security dependencies (MbedTLS 2.28.10, curl 8.7.1). See https://julialang.org/downloads/."
      ];
      sha256 = {
        x86_64-linux = "11kklq36yvmjxjn7d6qqm09ndn66mz9vscd9blh38khacsnrpmvg";
        aarch64-linux = "1a340894g83q2kgvbkzlkz68r43lwd20jfrhbyinjq2abiy2gpbv";
        aarch64-darwin = "1mamlr2irr0q2wndhmqrnkav4xlp7ig363r2xajglmn06f1cbw4a";
      };
    }) { }
  );
  julia_111-bin = wrapJulia (
    callPackage (import ./generic-bin.nix {
      version = "1.11.9";
      knownVulnerabilities = [
        "Julia 1.11 is end-of-life and vendors outdated security dependencies (MbedTLS 2.28.6, curl 8.6.0). See https://julialang.org/downloads/."
      ];
      sha256 = {
        x86_64-linux = "0dfy4wlrz6jbs7kd9r0bjk9d6sqgf4fakrxrnzwfl1bsdlsn6qxk";
        aarch64-linux = "0gk2zxkwz2yyg3im23jpgaxzixchyywm19nbh51szmniah31y1x2";
        aarch64-darwin = "1mrvycjlxs225sspdvvq4qbay1riyyjzqjs1d0xgqdkh6c6kv47d";
      };
    }) { }
  );
  julia_112-bin = wrapJulia (
    callPackage (import ./generic-bin.nix {
      version = "1.12.7";
      extraMeta.problems.removal = {
        message = "Julia 1.12 has been superseded by 1.13 and receives infrequent updates. See https://julialang.org/downloads/.";
        urls = [ "https://julialang.org/downloads/" ];
      };
      sha256 = {
        x86_64-linux = "1s39x8l6rgp6jw3b4bj3phaszm5h77g7rrhd4lslililcrvrwzjf";
        aarch64-linux = "1whyfcdf7bncz2n1ixxzf3h30slildgfx8a06a401wy74jsw0hwj";
        aarch64-darwin = "06b9r4a6zddqr1cg9cv206zmjbdaiz1rb5nr2f69qssvnbgwx3xg";
      };
    }) { }
  );
  julia_113-bin = wrapJulia (
    callPackage (import ./generic-bin.nix {
      version = "1.13.4";
      sha256 = {
        x86_64-linux = "0c21xka08bakf4nhcjagsahlh3js2bbn856laz6wryli7gqmh5ng";
        aarch64-linux = "1rad4x05xmb6v39fxxail2mxviby4snf9w2zr78fr8a93sslr0fi";
        aarch64-darwin = "1zm8p63k5s85rh4rcd30hm53cjs89vxfx1x9cakvkbfb7scs2n4f";
      };
    }) { }
  );
  julia_110 = wrapJulia (
    callPackage
      (import ./generic.nix {
        version = "1.10.14";
        hash = "sha256-dwFSM8jHZ7qhaeKjJJOadofG5BjVlokQKskjzyRJopk=";
        knownVulnerabilities = [
          "Julia 1.10 vendors outdated security dependencies (MbedTLS 2.28.10, curl 8.7.1). See https://julialang.org/downloads/."
        ];
        patches = [
          # Revert https://github.com/JuliaLang/julia/pull/55354
          # [build] Some improvements to the LLVM build system
          # Related: https://github.com/JuliaLang/julia/issues/55617
          (fetchpatch2 {
            url = "https://github.com/JuliaLang/julia/commit/0be37db8c5b5a440bd9a11960ae9c998027b7337.patch";
            revert = true;
            hash = "sha256-gXC3LE3AuHMlSdA4dW+rbAhJpSB6ZMaz9X1qrHDPX7Y=";
          })
        ];
      })
      {
        stdenv = gcc14Stdenv;
        gfortran = gfortran14;
      }
  );
  julia_111 = wrapJulia (
    callPackage
      (import ./generic.nix {
        version = "1.11.9";
        hash = "sha256-SX5jIfJfxQQfP2P5sCGtglFn+GZlOIyHgnQ3qrr8GSI=";
        knownVulnerabilities = [
          "Julia 1.11 is end-of-life and vendors outdated security dependencies (MbedTLS 2.28.6, curl 8.6.0). See https://julialang.org/downloads/."
        ];
        patches = [
          # stackwalk: derive glibc longjmp pointer mangling
          # https://github.com/JuliaLang/julia/pull/62776
          # Probably not needed after the next release on this branch (1.11.10+)
          (fetchpatch2 {
            url = "https://github.com/JuliaLang/julia/commit/6144379071697e734d374530c412e6ae3cd4715b.patch?full_index=1";
            hash = "sha256-BUNCMrduKBQtcovTCvhGKV1+liFkR1V+eKBgYT8bHkE=";
          })
        ];
      })
      {
        stdenv = gcc14Stdenv;
        gfortran = gfortran14;
      }
  );
  julia_112 = wrapJulia (
    callPackage
      (import ./generic.nix {
        version = "1.12.7";
        hash = "sha256-XH2Ft3HeMYXuyp+8LmFz2Lz2109oQYYiqenEOtdSr1E=";
        extraMeta.problems.removal = {
          message = "Julia 1.12 has been superseded by 1.13 and receives infrequent updates. See https://julialang.org/downloads/.";
          urls = [ "https://julialang.org/downloads/" ];
        };
        patches = [
          # stackwalk: derive glibc longjmp pointer mangling
          # https://github.com/JuliaLang/julia/pull/62777
          # Probably not needed after the next release on this branch (1.12.8+)
          (fetchpatch2 {
            url = "https://github.com/JuliaLang/julia/commit/3e2d8ff4d016f425a894113b7b77cc3b9dcb1cec.patch?full_index=1";
            hash = "sha256-R5H8Y/jksfo0HF9AzxQaEHWBYX8N7zZjzd5wFsrv4D0=";
          })
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          ./patches/1.12/0001-zlib-rpath.patch
          ./patches/1.12/0002-lbt-blas-detection.patch
        ];
      })
      (
        if stdenv.cc.isGNU then
          {
            stdenv = gcc14Stdenv;
            gfortran = gfortran14;
          }
        else
          { }
      )
  );
  julia_113 = wrapJulia (
    callPackage
      (import ./generic.nix {
        version = "1.13.4";
        hash = "sha256-VbtEQsiHo+mfKHtTxGf91eeON2NE6iqEhldC0Ton1xw=";
        patches = [
          # Upstream only sets CMAKE_BUILD_RPATH on Darwin (JuliaLang/julia#63103).
          # On Linux in the Nix sandbox, intermediate build tools like llvm-min-tblgen
          # need build_shlibdir in RPATH to find bundled libz/libzstd during LLVM compilation.
          ./patches/1.13/0001-llvm-zlib-rpath.patch
          # Copy GCC's libgcc_s.so linker script (GROUP ( libgcc_s.so.1 -lgcc ))
          # instead of symlinking libgcc_s.so.1, which shadowed the linker script
          # when deps/llvm.mk passed -L$(build_shlibdir) and broke aarch64-linux
          # linking with undefined outline-atomics symbols (__aarch64_ldadd*, etc.).
          # Upstream fix (USE_BINARYBUILDER_CSL=0 hunk; hunk 2 is for BinaryBuilder
          # and conflicts with JuliaLang/julia#63085 on release-1.13):
          # https://github.com/JuliaLang/julia/pull/61948
          # https://github.com/JuliaLang/julia/issues/61824
          (fetchpatch2 {
            url = "https://github.com/JuliaLang/julia/commit/cc9d28606f806a0751b81ffb9848e5410b3b36ca.patch?full_index=1";
            includes = [ "deps/csl.mk" ];
            hunks = [ 1 ];
            hash = "sha256-UfoG7cu9zjRoXsPBkQ6kw/C04f8EHswcNQ5HPL1hx2w=";
          })
        ];
      })
      (
        if stdenv.cc.isGNU then
          {
            stdenv = gcc14Stdenv;
            gfortran = gfortran14;
          }
        else
          { }
      )
  );
}
