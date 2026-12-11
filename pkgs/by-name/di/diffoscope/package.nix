{
  lib,
  stdenv,
  aapt,
  abootimg,
  acl,
  apksigcopier,
  apksigner,
  apktool,
  asar,
  binutils-unwrapped-all-targets,
  bzip2,
  cbfstool,
  cdrkit,
  colord,
  colordiff,
  coreutils,
  cpio,
  db,
  diffutils,
  docutils,
  dtc,
  e2fsprogs,
  enableBloat ? true,
  enjarify,
  fetchurl,
  ffmpeg,
  file,
  findutils,
  fontforge-fonttools,
  fpc,
  gettext,
  ghc,
  ghostscriptX,
  giflib,
  gnumeric,
  gnupg,
  gnutar,
  gzip,
  hdf5,
  help2man,
  html2text,
  imagemagick,
  installShellFiles,
  jdk8,
  libarchive,
  libcaca,
  libxmlb,
  llvm,
  lz4,
  lzip,
  mono,
  ocaml-ng,
  odt2txt,
  oggvideotools,
  openssh,
  openssl,
  p7zip,
  pdftk,
  perl,
  pgpdump,
  poppler-utils,
  procyon,
  python3,
  qemu,
  R,
  sng,
  sqlite,
  squashfs-tools,
  systemdUkify,
  tcpdump,
  ubootTools,
  unzip,
  wabt,
  xmlbeans,
  xxd,
  xz,
  zip,
  zstd,
  # updater only
  writeScript,
}:

let
  python = python3.override {
    self = python;
    packageOverrides = final: prev: {
      # version 4 or newer would log the following error but tests currently don't fail because radare2 is disabled
      # ValueError: argument TNULL is not a TLSH hex string
      tlsh = prev.tlsh.overridePythonAttrs (
        { src, ... }:
        let
          version = "3.19.1";
        in
        {
          inherit version;
          src = src.override {
            tag = version;
            hash = "sha256-ZYEjT/yShfA4+zpbGOtaFOx1nSSOWPtMvskPhHv3c9U=";
          };

          postPatch = ''
            substituteInPlace py_ext/setup.py \
              --replace-fail "0.2.0" "${version}"
          '';
        }
      );
    };
  };
in

# Note: when upgrading this package, please run the list-missing-tools.sh script as described below!
python.pkgs.buildPythonApplication rec {
  pname = "diffoscope";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "341";
=======
<<<<<<< HEAD
  version = "341";
=======
  version = "342";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "342";
=======
  version = "341";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchurl {
    url = "https://diffoscope.org/archive/diffoscope-${version}.tar.bz2";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-wcta4UMCqE4IB7smgPYfg6S4Z3UiRqpCZ/i8F/zVQro=";
=======
<<<<<<< HEAD
    hash = "sha256-wcta4UMCqE4IB7smgPYfg6S4Z3UiRqpCZ/i8F/zVQro=";
=======
    hash = "sha256-BOP6fM8nlTwkCqh6Elod5TggTIgM5nBHaQFuBDOd3ls=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-BOP6fM8nlTwkCqh6Elod5TggTIgM5nBHaQFuBDOd3ls=";
=======
    hash = "sha256-wcta4UMCqE4IB7smgPYfg6S4Z3UiRqpCZ/i8F/zVQro=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  outputs = [
    "out"
    "man"
  ];

  patches = [
    ./ignore_links.patch
  ];

  postPatch = ''
    # When generating manpage, use the installed version
    substituteInPlace doc/Makefile --replace-fail "../bin" "$out/bin"
  '';

  nativeBuildInputs = [
    docutils
    help2man
    installShellFiles
  ];

  build-system = with python.pkgs; [ setuptools ];

  # Most of the non-Python dependencies here are optional command-line tools for various file-format parsers.
  # To help figuring out what's missing from the list, run: ./pkgs/by-name/di/diffoscope/list-missing-tools.sh
  #
  # Still missing these tools:
  # Android-specific tools:
  # dexdump
  # Darwin-specific tools (llvm-lipo and llvm-otool don't suffice):
  # lipo
  # otool
  # Other tools:
  # docx2txt (needs Debian's package called this, not the python package)
  # radare2 (the exact output of the r2 version debian ships is expected, and our more recent version has a slightly different one)
  #
  # We filter automatically all packages for the host platform (some dependencies are not supported on Darwin, aarch64, etc.).
  # Packages which are marked broken for a platform are not automatically filtered to avoid accidentally removing them without noticing it.
  pythonPath = lib.filter (lib.meta.availableOn stdenv.hostPlatform) (
    [
      acl
      binutils-unwrapped-all-targets
      bzip2
      cdrkit
      colordiff
      coreutils
      cpio
      db
      diffutils
      dtc
      e2fsprogs
      file
      findutils
      fontforge-fonttools
      gettext
      gnutar
      gzip
      html2text
      libarchive
      libxmlb
      lz4
      lzip
      openssl
      pgpdump
      sng
      sqlite
      squashfs-tools
      unzip
      xxd
      xz
      zip
      zstd
    ]
    ++ (with python.pkgs; [
      argcomplete
      defusedxml
      jsbeautifier
      jsondiff
      libarchive-c
      progressbar
      pypdf
      python-debian
      python-magic
      pyxattr
      rpm
      tlsh
    ])
    ++ lib.optionals enableBloat (
      [
        abootimg
        apksigcopier
        apksigner
        asar
        cbfstool
        colord
        enjarify
        ffmpeg
        fpc
        ghc
        ghostscriptX
        giflib
        gnumeric
        gnupg
        hdf5
        imagemagick
        jdk8
        libcaca
        llvm
        mono
        ocaml-ng.ocamlPackages_5_4.ocaml
        odt2txt
        oggvideotools
        openssh
        p7zip
        pdftk
        perl
        poppler-utils
        procyon
        qemu
        R
        systemdUkify
        tcpdump
        ubootTools
        wabt
        xmlbeans
      ]
      ++ (with python.pkgs; [
        androguard
        black
        guestfs
        h5py
        pdfminer-six
        r2pipe
      ])
      # Causes an eval failure
      # See https://github.com/NixOS/nixpkgs/issues/463873
      ++ lib.optionals (!stdenv.hostPlatform.isLinux || !stdenv.hostPlatform.isAarch64) [
        aapt
        apktool
      ]
    )
  );

  nativeCheckInputs = with python.pkgs; [ pytestCheckHook ] ++ pythonPath;

  pytestFlags = [
    # Always show more information when tests fail
    "-vv"
  ];

  preCheck = lib.optionalString (enableBloat && stdenv.hostPlatform.isDarwin) ''
    # h5dump is in hdf5's bin output, but its dylibs are in the out output.
    export DYLD_LIBRARY_PATH="${lib.makeLibraryPath [ hdf5 ]}''${DYLD_LIBRARY_PATH:+:''${DYLD_LIBRARY_PATH}}"
  '';

  makeWrapperArgs = lib.optionals enableBloat (
    [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath [ hdf5 ])
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      "--prefix"
      "DYLD_LIBRARY_PATH"
      ":"
      (lib.makeLibraryPath [ hdf5 ])
    ]
  );

  postInstall = ''
    make -C doc
    installManPage doc/diffoscope.1
  '';

  disabledTests = [
    "test_sbin_added_to_path"
    "test_diff_meta"
    "test_diff_meta2"

    # Fails because it fails to determine llvm version
    "test_item3_deflate_llvm_bitcode"

    # Flaky test on Linux and Darwin
    "test_non_unicode_filename"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Disable flaky tests on Darwin
    "test_listing"
    "test_symlink_root"

    # Appears to be a sandbox related issue
    "test_trim_stderr_in_command"
    # Seems to be a bug caused by having different versions of rdata than
    # expected. Will file upstream.
    "test_item_rdb"
    # Caused by getting an otool command instead of llvm-objdump. Could be Nix
    # setup, could be upstream bug. Will file upstream.
    "test_libmix_differences"
  ];

  disabledTestPaths = lib.optionals stdenv.hostPlatform.isDarwin [
    "tests/comparators/test_git.py"
    "tests/comparators/test_java.py"
    "tests/comparators/test_uimage.py"
    "tests/comparators/test_device.py"
    "tests/comparators/test_macho.py"
    # OSError: AF_UNIX path too long
    "tests/comparators/test_sockets.py"
    # Attempts a recursive call to pytestCheckHook
    "tests/comparators/test_rpm.py"
  ];

  passthru = {
    updateScript = writeScript "update-diffoscope" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl pcre2 common-updater-scripts

      set -eu -o pipefail

      # Expect the text in format of "Latest release: 198 (31 Dec 2021)"'.
      newVersion="$(curl -s https://diffoscope.org/ | pcre2grep -o1 'Latest release: ([0-9]+)')"
      update-source-version ${pname} "$newVersion"
    '';
  };

  meta = {
    description = "Perform in-depth comparison of files, archives, and directories";
    longDescription = ''
      diffoscope will try to get to the bottom of what makes files or directories
      different. It will recursively unpack archives of many kinds and transform
      various binary formats into more human readable form to compare them. It can
      compare two tarballs, ISO images, or PDF just as easily. The differences can
      be shown in a text or HTML report.

      diffoscope is developed as part of the "reproducible builds" Debian
      project and was formerly known as "debbindiff".
    '';
    homepage = "https://diffoscope.org/";
    changelog = "https://diffoscope.org/news/diffoscope-${version}-released/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      danielfullmer
      mdaniels5757
    ];
    platforms = lib.platforms.unix;
    mainProgram = "diffoscope";
  };
}
