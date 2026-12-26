{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  autoreconfHook,
  perl,
  gdb,
  bashNonInteractive,
  writeScript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "valgrind";
  version = "3.28.0";

  src = fetchurl {
    url = "https://sourceware.org/pub/valgrind/valgrind-${finalAttrs.version}.tar.bz2";
    hash = "sha256-n3oY0SjwXTqA/qU+aVPzSq1yAKQlzq7kYJmop5in3Zw=";
  };

  patches = [
    # i686 test fix
    (fetchpatch {
      name = "i686-test.patch";
      url = "https://sourceware.org/git/?p=valgrind.git;a=patch;h=492dde29d21760699ee6d0d7aa0a87e0de57d76e";
      excludes = [ "NEWS" ];
      hash = "sha256-WfkLKR/h1J1NBHUFv0rlfhuWP4mc3SsQzTnTo7ij9Ps=";
    })

    # Fix checks on Musl.
    # https://bugs.kde.org/show_bug.cgi?id=453929
    (fetchpatch {
      url = "https://bugsfiles.kde.org/attachment.cgi?id=148912";
      sha256 = "Za+7K93pgnuEUQ+jDItEzWlN0izhbynX2crSOXBBY/I=";
    })
    # https://bugs.kde.org/show_bug.cgi?id=511548
    (fetchpatch {
      url = "https://bugsfiles.kde.org/attachment.cgi?id=186451";
      hash = "sha256-IGmyHwwGoy00hcz3XxQSDcwcU8zHLBJ9dfqTvWDQ520=";
    })

    # Fix build on armv7l.
    # see also https://bugs.kde.org/show_bug.cgi?id=454346
    (fetchpatch {
      url = "https://git.yoctoproject.org/poky/plain/meta/recipes-devtools/valgrind/valgrind/use-appropriate-march-mcpu-mfpu-for-ARM-test-apps.patch?id=b7a9250590a16f1bdc8c7b563da428df814d4292";
      sha256 = "sha256-sBZzn98Sf/ETFv8ubivgA6Y6fBNcyR8beB3ICDAyAH0=";
    })
  ]
  ++ lib.optionals (!lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform) [
    # https://bugs.kde.org/show_bug.cgi?id=527723
    (fetchpatch {
      name = "configure-arm64-probes-cross.patch";
      url = "https://sourceware.org/git/?p=valgrind.git;a=patch;h=74e91f2970fc90a76f616c679a81b98e1f303257";
      excludes = [ "NEWS" ];
      hash = "sha256-ESIF3kvjtBKT21IY5u9P25oS18gj/Hvw3ZY+SUDWC8s=";
    })
  ];

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ];

  hardeningDisable = [
    "stackprotector"
  ];

  # Perl is needed for `callgrind_{annotate,control}'.
  buildInputs = [
    perl
    bashNonInteractive
  ];

  # Perl is also a native build input.
  # GDB is needed to provide a sane default for `--db-command',
  # but it can be null (e.g. for valgrind-light).
  nativeBuildInputs = [
    autoreconfHook
    perl
    gdb
  ];

  strictDeps = true;

  enableParallelBuilding = true;
  separateDebugInfo = stdenv.hostPlatform.isLinux;

  preConfigure = lib.optionalString stdenv.hostPlatform.isFreeBSD ''
    substituteInPlace configure --replace-fail '`uname -r`' ${stdenv.cc.libc.version}-
  '';

  configureFlags = lib.optional stdenv.hostPlatform.isx86_64 "--enable-only64bit";

  doCheck = true;

  postInstall = ''
    for i in $out/libexec/valgrind/*.supp; do
      substituteInPlace $i \
        --replace 'obj:/lib' 'obj:*/lib' \
        --replace 'obj:/usr/X11R6/lib' 'obj:*/lib' \
        --replace 'obj:/usr/lib' 'obj:*/lib'
    done
  '';

  passthru = {
    updateScript = writeScript "update-valgrind" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl pcre2 common-updater-scripts

      set -eu -o pipefail

      # Expect the text in format of:
      #  'Current release: <a href="/downloads/current.html#current">valgrind-3.19.0</a>'
      new_version="$(curl -s https://valgrind.org/ |
          pcre2grep -o1 'Current release: .*>valgrind-([0-9.]+)</a>')"
      update-source-version valgrind "$new_version"
    '';
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://valgrind.org/";
    description = "Debugging and profiling tool suite";

    longDescription = ''
      Valgrind is an award-winning instrumentation framework for
      building dynamic analysis tools.  There are Valgrind tools that
      can automatically detect many memory management and threading
      bugs, and profile your programs in detail.  You can also use
      Valgrind to build new tools.
    '';

    license = lib.licenses.gpl3Plus;
    mainProgram = "valgrind";

    maintainers = with lib.maintainers; [ albfsg ];

    platforms =
      with lib.platforms;
      lib.intersectLists (x86 ++ power ++ s390x ++ armv7 ++ aarch64 ++ mips ++ riscv64) (
        darwin ++ freebsd ++ illumos ++ linux
      );
    badPlatforms = [ lib.systems.inspect.platformPatterns.isStatic ];
    # See: <https://hydra.nixos.org/build/128521440/nixlog/2>
    #
    # Darwin‐specific derivation logic has been removed, check the
    # history if you want to fix this.
    broken = stdenv.hostPlatform.isDarwin;
  };
})
