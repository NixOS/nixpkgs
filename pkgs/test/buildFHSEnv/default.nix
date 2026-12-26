{
  lib,
  buildFHSEnv,
  runCommand,
  stdenv,
  fetchurl,
  dpkg,
  glibc,
  callPackage,
  writeShellScript,
}:

let
  getSharedObjectFromDebian =
    sharedObjectName: src:
    stdenv.mkDerivation {
      name = "${sharedObjectName}-fetcher";
      inherit src;
      nativeBuildInputs = [
        dpkg
      ];
      dontBuild = true;
      dontConfigure = true;
      dontFixup = true;
      installPhase = ''
        echo shared objects found are:
        ls -l usr/lib/*/
        cp usr/lib/*/${sharedObjectName} $out
      '';
    };

  makeSharedObjectTest =
    sharedObject: targetPkgs:
    let
      lddFHSEnv = buildFHSEnv {
        name = "ldd-with-ncurses-FHS-env";
        inherit targetPkgs;
        runScript = "ldd";
      };
      ldd-in-FHS = "${lddFHSEnv}/bin/${lddFHSEnv.name}";
      ldd = "${lib.getBin glibc}/bin/ldd";
      find_libFHSEnv = buildFHSEnv {
        name = "ls-with-ncurses-FHS-env";
        targetPkgs = p: [
          p.ncurses5
        ];
        runScript = "find /lib/ -executable";
      };
      find_lib-in-FHS = "${find_libFHSEnv}/bin/${find_libFHSEnv.name}";
    in
    runCommand "FHS-lib-test"
      {
        meta = {
          # Downloads an x86_64-linux only binary
          platforms = [ "x86_64-linux" ];
        };
      }
      ''
        echo original ldd output is:
        ${ldd} ${sharedObject}
        lddOutput="$(${ldd-in-FHS} ${sharedObject})"
        echo ldd output inside FHS is:
        echo "$lddOutput"
        if echo $lddOutput | grep -q "not found"; then
          echo "shared object could not find all dependencies in the FHS!"
          echo The libraries below where found in the FHS:
          ${find_lib-in-FHS}
          exit 1
        else
          echo $lddOutput > $out
        fi
      '';

in
{
  # This test proves an issue with buildFHSEnv - don't expect it to succeed,
  # this is discussed in https://github.com/NixOS/nixpkgs/pull/279844 .
  libtinfo =
    makeSharedObjectTest
      (getSharedObjectFromDebian "libedit.so.2.0.70" (fetchurl {
        url = "mirror://debian/pool/main/libe/libedit/libedit2_3.1-20221030-2_amd64.deb";
        hash = "sha256-HPFKvycW0yedsS0GV6VzfPcAdKHnHTvfcyBmJePInOY=";
      }))
      (p: [
        p.libtinfo
        p.libbsd
      ]);

  liblzma =
    makeSharedObjectTest
      (getSharedObjectFromDebian "libxml2.so.2.9.14" (fetchurl {
        url = "mirror://debian/pool/main/libx/libxml2/libxml2_2.9.14+dfsg-1.3~deb12u1_amd64.deb";
        hash = "sha256-NbdstwOPwclAIEpPBfM/+3nQJzU85Gk5fZrc+Pmz4ac=";
      }))
      (p: [
        p.xz
        p.zlib
        p.icu72
      ]);

  clang-gcc-installation =
    let
      checkMulti = stdenv.hostPlatform.system == "x86_64-linux";
      gccVersion = stdenv.cc.cc.version;
      dynamicLinker = "/lib/${baseNameOf stdenv.cc.bintools.dynamicLinker}";
      fhsEnv = buildFHSEnv {
        name = "clang-gcc-installation-FHS-env";
        targetPkgs = p: [
          p.llvmPackages.clang-unwrapped
          p.binutils-unwrapped
          p.glibc.dev
        ];
        multiPkgs = p: [ p.gcc ];
        multiArch = checkMulti;
        runScript = writeShellScript "check-clang-gcc-installation" ''
          set -euo pipefail
          cd "$(mktemp -d)"

          clang -v 2>&1 | tee clang-v.log
          grep -E "^Selected GCC installation: /usr/lib(64)?/gcc/${stdenv.hostPlatform.config}/${gccVersion}$" clang-v.log

          printf 'int main(void) { return 0; }\n' > main.c
          clang --rtlib=libgcc main.c -o main-c
          ${dynamicLinker} ./main-c

          printf '#include <string>\n#include <vector>\nint main() { std::vector<std::string> v{"a"}; return v.size() - 1; }\n' > main.cc
          clang++ --rtlib=libgcc main.cc -o main-cc
          ${dynamicLinker} ./main-cc

          ${lib.optionalString checkMulti ''
            clang --target=i686-unknown-linux-gnu -v 2>&1 | tee clang-v-32.log
            grep -E "^Selected GCC installation: /usr/lib32/gcc/i686-unknown-linux-gnu/${gccVersion}$" clang-v-32.log
            clang --target=i686-unknown-linux-gnu --rtlib=libgcc main.c -o main-c-32
            /lib/ld-linux.so.2 ./main-c-32
          ''}
        '';
      };
    in
    runCommand "FHS-clang-gcc-installation-test"
      {
        meta.platforms = lib.platforms.linux;
      }
      ''
        ${fhsEnv}/bin/${fhsEnv.name}
        touch $out
      '';
}
