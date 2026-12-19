{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  installShellFiles,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pdisk";
  version = "0.10";

  __structuredAttrs = true;

  # Official source upload
  src = fetchFromGitHub {
    owner = "apple-oss-distributions";
    repo = "pdisk";
    tag = "pdisk-${lib.versions.minor finalAttrs.version}";
    hash = "sha256-+gBgnk/1juEHE0nXaz7laUaH7sxrX5SzsLGr0PHsdHs=";
  };

  # Patches from fork
  patches = [
    # Fix makefile for Unix
    (fetchpatch {
      name = "1001-pdisk-makefile-Add-missing-source-and-object-files.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/f85d8870a858742b6129377056c1e23fbfb685cf.patch";
      hash = "sha256-jeq8yFbLj4n4gWaGXLpse0NXpduJs7/4cbc1rtR9Fv4=";
    })

    # Fix lseek usage in file_media.c
    (fetchpatch {
      name = "1002-pdisk-file_media.c-Switch-llseek-to-lseek.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/30eca7e25689a87a61fdbddcad677db0b6c3aff4.patch";
      hash = "sha256-81+aR12iyStsnUoGTKhMXjQZ3pKtvJyUYseZ+ZihNVQ=";
    })

    # Fix open_partition_map call in cvt_pt.c
    (fetchpatch {
      name = "1003-pdisk-cvt_pt.c-Fix-missing-argument-to-open_partition_map.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/d0def88cd71be3d23603abc5bcd49246f85a9829.patch";
      hash = "sha256-2hX/ltJZsx7RcSoGXedwaEOGoSPlsOL5ycO6bKR1Qqk=";
    })

    # Replace removed sys_nerr and sys_errlist with strerror
    (fetchpatch {
      name = "1004-pdisk-errors.c-Replace-sys_nerr-and-sys_errlist-with-strerror-on-Linux.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/d23e1b90f107cf30093f5cec7ac72549a965bff1.patch";
      hash = "sha256-nfYdZfJBeOgm65xJcuIGUgBdJ7eoopCnLO09Cp5+gnM=";
    })

    # Fix missing includes on Linux
    (fetchpatch {
      name = "1005-pdisk-cmdline.c-Fix-missing-includes-on-Linux.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/b8f218e9f52aafba106584f3a724701357a41d07.patch";
      hash = "sha256-uE5iOnsM8PYiVfUxeDvbqdyYS0TwcCmJZEv++4C6HT4=";
    })

    # Set required C standard
    (fetchpatch {
      name = "1006-pdisk-makefile-Set-C-standard.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/5f6b67c2f3b11fab38f653d1fece5a8e7deff72f.patch";
      hash = "sha256-GmAT7X3y4zRyI8Q+Rxfs6vLSBJFIjkY2G9MgtH8VlLQ=";
    })

    # Make off_t/lseek stuff more consistent, fixes building w/ musl
    (fetchpatch {
      name = "1007-pdisk-file_media.c-Unified-off_t-lseek-stuff.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/3c87a0a7dac6f30b593e3f16638756adac23539b.patch";
      hash = "sha256-X8hWQUY/zf7wY+HXsCD89XRTqK0+FXPPLJxVyjSFGKA=";
    })

    # Drop ObjectiveC-ism
    (fetchpatch {
      name = "1008-pdisk-cmdline.c-Change-import-to-include.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/9776b9295aee4c784d0c723c75faa422d1651581.patch";
      hash = "sha256-T8bX4+dLvRjnUZZ5a7R+ccJL0nXKL/xUfLRc3D6TPbE=";
    })

    # Fix use-after-free warning (not actual use-after-free)
    (fetchpatch {
      name = "1009-pdisk-io.c-Fix-use-after-free-warning.patch";
      url = "https://codeberg.org/OPNA2608/pdisk-patched/commit/0746d5cabb2291175d1940a5c7f19aea25fa648f.patch";
      hash = "sha256-L03PjonFHP1NIP3AhCeSXAng6Wv0zkeGkgcs0300IeM=";
    })
  ];

  postPatch =
    # Cross correctness
    ''
      substituteInPlace makefile \
        --replace-fail 'cc' '${stdenv.cc.targetPrefix}cc'
    ''
    # Need some frameworks on macOS
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      substituteInPlace makefile \
        --replace-fail 'cc -o' 'cc -framework CoreFoundation -framework IOKit -o'
    '';

  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
  ];

  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall

    for exe in pdisk cvt_pt; do
      install -Dm755 -t $out/bin $exe
    done

    installManPage pdisk.8
    install -Dm644 pdisk.html $out/share/doc/pdisk/pdisk.html

    runHook postInstall
  '';

  meta = {
    description = "Low-level Apple partition table editor for Linux, OSS Apple version w/ patches";
    longDescription = ''
      pdisk is an editor for Apple's 68k & PowerPC partition scheme called APM (Apple Partition Map),
      developed for the MkLinux project:
      https://www.mklinux.org

      Official releases of pdisk are part of Apple's open source releases:
      https://github.com/apple-oss-distributions/pdisk

      Due to bitrot in the non-macOS parts of the codebase, patches from the following fork are being
      used:
      https://codeberg.org/OPNA2608/pdisk-patched
    '';
    homepage = "https://codeberg.org/OPNA2608/pdisk-patched";
    license =
      with lib.licenses;
      AND [
        hpnd # original license statements seems to match this (in files that are shared with mac-fdisk)
        apple-psl10 # new files
      ];
    mainProgram = "pdisk";
    maintainers = with lib.maintainers; [ OPNA2608 ];
    platforms = lib.platforms.unix;
  };
})
