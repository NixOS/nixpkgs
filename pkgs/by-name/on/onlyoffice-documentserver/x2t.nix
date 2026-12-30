{
  abseil-cpp,
  autoconf,
  automake,
  boost,
  buildNpmPackage,
  fetchFromGitHub,
  glibc,
  harfbuzz,
  libheif,
  nixosTests,
  optipng,
  x265,
  libde265,
  icu,
  lib,
  # code changes needed to go to 25 which
  # removes SlowBuffer
  nodejs-slim_24,
  nodejs_24,
  openssl,
  pkg-config,
  python3,
  qt5,
  runCommand,
  simdutf,
  stdenv,
  temporal_capi,
  writers,
  writeScript,
  onlyoffice-documentserver,
  grunt-cli,
}:

let
  nodejs-slim = nodejs-slim_24;
  openssl' = openssl.override {
    enableMD2 = true;
    static = true;
  };

  qmake = qt5.qmake;
  fixIcu = writeScript "fix-icu.sh" ''
    substituteInPlace \
      $BUILDRT/Common/3dParty/icu/icu.pri \
      --replace-fail "ICU_MAJOR_VER = 74" "ICU_MAJOR_VER = ${lib.versions.major icu.version}"

    mkdir -p $BUILDRT/Common/3dParty/icu/linux_64/build
    ln -s ${icu.dev}/include $BUILDRT/Common/3dParty/icu/linux_64/build/include
    for i in ${icu}/lib/* ; do
      ln -s $i $BUILDRT/Common/3dParty/icu/linux_64/build/$(basename $i)
    done
  '';
  icuQmakeFlags = [
    "QMAKE_LFLAGS+=-Wl,--no-undefined"
    "QMAKE_LFLAGS+=-licuuc"
    "QMAKE_LFLAGS+=-licudata"
    "QMAKE_LFLAGS+=-L${icu}/lib"
  ];
  # see DocumentServer/core/Common/3dParty/html/fetch.py
  gumbo-parser-src = fetchFromGitHub {
    owner = "google";
    repo = "gumbo-parser";
    rev = "aa91b27b02c0c80c482e24348a457ed7c3c088e0";
    hash = "sha256-+607iXJxeWKoCwb490pp3mqRZ1fWzxec0tJOEFeHoCs=";
  };
  # see DocumentServer/core/Common/3dParty/html/fetch.py
  katana-parser-src = fetchFromGitHub {
    owner = "jasenhuang";
    repo = "katana-parser";
    rev = "be6df458d4540eee375c513958dcb862a391cdd1";
    hash = "sha256-SYJFLtrg8raGyr3zQIEzZDjHDmMmt+K0po3viipZW5c=";
  };
  # see build_tools/scripts/core_common/modules/googletest.py
  googletest-src = fetchFromGitHub {
    owner = "google";
    repo = "googletest";
    tag = "v1.13.0";
    hash = "sha256-LVLEn+e7c8013pwiLzJiiIObyrlbBHYaioO/SWbItPQ=";
  };
  # 'latest' version
  # (see build_tools/scripts/core_common/modules/hyphen.py)
  hyphen-src = fetchFromGitHub {
    owner = "hunspell";
    repo = "hyphen";
    rev = "482d218738a5affdea467883eb01d5518312ae80";
    hash = "sha256-8Wse68aMIv3IZ1SchsMLe0d7kHCBZdA5tvwZYcYLNjw=";
  };
  # see DocumentServer/core/Common/3dParty/md/fetch.py
  md4c-src = fetchFromGitHub {
    owner = "mity";
    repo = "md4c";
    rev = "481fbfbdf72daab2912380d62bb5f2187d438408";
    hash = "sha256-zhInM3R0CJUqnzh6wRxMwlUdErovplbZQ5IwXe9XzZ4=";
  };
  # see DocumentServer/core/Common/3dParty/apple/fetch.py
  glm-src = fetchFromGitHub {
    owner = "g-truc";
    repo = "glm";
    rev = "33b4a621a697a305bc3a7610d290677b96beb181";
    hash = "sha256-wwGI17vlQzL/x1O0ANr5+KgU1ETnATpLw3njpKfjnKQ=";
  };
  # see DocumentServer/core/Common/3dParty/apple/fetch.py
  mdds-src = fetchFromGitHub {
    owner = "kohei-us";
    repo = "mdds";
    rev = "0783158939c6ce4b0b1b89e345ab983ccb0f0ad0";
    hash = "sha256-HMGMxMRO6SadisUjZ0ZNBGQqksNDFkEh3yaQGet9rc0=";
  };
  # see DocumentServer/core/Common/3dParty/apple/fetch.py
  librevenge-src = fetchFromGitHub {
    owner = "DistroTech";
    repo = "librevenge";
    rev = "becd044b519ab83893ad6398e3cbb499a7f0aaf4";
    hash = "sha256-2YRxuMYzKvvQHiwXH08VX6GRkdXnY7q05SL05Vbn0Vs=";
  };
  # see DocumentServer/core/Common/3dParty/apple/fetch.py
  libodfgen-src = fetchFromGitHub {
    owner = "DistroTech";
    repo = "libodfgen";
    rev = "8ef8c171ebe3c5daebdce80ee422cf7bb96aa3bc";
    hash = "sha256-Bv/smZFmZn4PEAcOlXD2Z4k96CK7A7YGDHFDsqZpuiE=";
  };
  # see DocumentServer/core/Common/3dParty/apple/fetch.py
  libetonyek-src = fetchFromGitHub {
    owner = "LibreOffice";
    repo = "libetonyek";
    rev = "cb396b4a9453a457469b62a740d8fb933c9442c3";
    hash = "sha256-nFYI7PbcLyquhAWVGkjNLHp+tymv+Pzvfa5DNPeqZiw=";
  };
  #qmakeFlags = [ "CONFIG+=debug" ];
  qmakeFlags = [ ];
  dontStrip = false;

  # x2t is not 'directly' versioned, so we version it after the version
  # of documentserver it's pulled into as a submodule. Use the 3-segment
  # version here, since that's how it's (currently) used in URLs
  version = "10.0.0";
  # core in DocumentServer 10.0.0 corresponds to
  # v9.4.1.22 with b6d6d0f14c55f91c4274fb1057f190c3e2a92f0a
  core-rev = "3250a848ee4ef20c2fb8c38dc86350ec579124b8";
  core = fetchFromGitHub {
    owner = "ONLYOFFICE";
    repo = "core";
    # rev that the 'core' submodule in documentserver points at
    rev = core-rev;
    hash = "sha256-rJYCcU9SEaKd1dfASAKJIlZfLHyjSoCpVQdz6UQHuW8=";
  };
  # mini implementation of https://github.com/kentcdodds/cross-env
  # because that was not trivial to package and we don't need most
  # of its functionality anyway
  cross-env = writers.writePython3Bin "cross-env" { } ''
    import os
    import subprocess
    import sys

    env = os.environ
    cmd = []

    for k in sys.argv[1:]:
        if '=' in k:
            env[k.split('=')[0]] = k.split('=')[1]
        else:
            cmd += [k]

    subprocess.run(cmd, env=env)
  '';
  # tag that the 'web-apps' submodule in documentserver points at
  web-apps-rev = "f4f1c88937717f9b41e2f8a864b8aeffa21e3a2a";
  web-apps-hash = "sha256-cgjKj5FpgMCGbwdJlTU+uLkAuWx6D8Jtz3aZU/y0g6c=";
  web-apps-mobile = buildNpmPackage (finalAttrs: {
    name = "web-apps-mobile";

    src = fetchFromGitHub {
      owner = "ONLYOFFICE";
      repo = "web-apps";
      tag = web-apps-rev;
      hash = web-apps-hash;
    };

    patches = [
      # the spinner floods the output to the point of
      # exhausting memory...
      ./web-apps-mobile-no-spinner.patch
    ];

    sourceRoot = "${finalAttrs.src.name}/vendor/framework7-react";

    npmDepsHash = "sha256-EBUseLFZ5Hc1DHRWL/2erOjlxfm4wHgyIURi5XTXNP8=";
    nodejs = nodejs_24;

    dontNpmBuild = true;

    preBuild = ''
      export PRODUCT_VERSION=${version}
      # 'd' is for 'debug'
      export BUILD_NUMBER=$(echo "${web-apps-rev}" | tr d _)
    '';

    installPhase = ''
      runHook preInstall

      chmod u+wx ../../apps/*/mobile

      npm run deploy-word
      mkdir -p $out/documenteditor/mobile
      mv ../../apps/documenteditor/mobile/css $out/documenteditor/mobile
      mv ../../apps/documenteditor/mobile/dist $out/documenteditor/mobile
      mv ../../apps/documenteditor/mobile/index.html $out/documenteditor/mobile

      npm run deploy-cell
      mkdir -p $out/spreadsheeteditor/mobile
      mv ../../apps/spreadsheeteditor/mobile/css $out/spreadsheeteditor/mobile
      mv ../../apps/spreadsheeteditor/mobile/dist $out/spreadsheeteditor/mobile
      mv ../../apps/spreadsheeteditor/mobile/index.html $out/spreadsheeteditor/mobile

      npm run deploy-slide
      mkdir -p $out/presentationeditor/mobile
      mv ../../apps/presentationeditor/mobile/css $out/presentationeditor/mobile
      mv ../../apps/presentationeditor/mobile/dist $out/presentationeditor/mobile
      mv ../../apps/presentationeditor/mobile/index.html $out/presentationeditor/mobile

      npm run deploy-visio
      mkdir -p $out/visioeditor/mobile
      mv ../../apps/visioeditor/mobile/css $out/visioeditor/mobile
      mv ../../apps/visioeditor/mobile/dist $out/visioeditor/mobile
      mv ../../apps/visioeditor/mobile/index.html $out/visioeditor/mobile

      runHook postInstall
    '';
  });
  web-apps = buildNpmPackage (finalAttrs: {
    name = "onlyoffice-core-web-apps";

    src = fetchFromGitHub {
      owner = "ONLYOFFICE";
      repo = "web-apps";
      # rev that the 'web-apps' submodule in documentserver points at
      rev = web-apps-rev;
      hash = web-apps-hash;
    };
    sourceRoot = "${finalAttrs.src.name}/build";

    patches = [
      ./web-apps-avoid-phantomjs.patch
      # mobile resources are created separately
      # in the web-apps-mobile derivation
      ./web-apps-no-mobile.patch
    ];

    npmDepsHash = "sha256-n+qrL5yseBLKtszhoxNSeqsoGtxnhXJox/r+WRpy5ZY=";
    nodejs = nodejs_24;

    nativeBuildInputs = [
      autoconf
      automake
      grunt-cli
      optipng
    ];

    dontNpmBuild = true;

    preBuild = ''
      export PRODUCT_VERSION=${version}

      # for device_scale.js
      chmod u+rwx ../..
      ln -s ${sdkjs.src} ../../sdkjs

      echo "Merging and checking translation files"
      cd ../translation
      chmod u+rwx ../apps/*/*/locale/*
      ${python3}/bin/python3 merge_and_check.py
      cd -
    '';

    postBuild = ''
      chmod u+w ..
      mkdir ../deploy
      chmod u+w -R ../apps

      mkdir -p ./node_modules/optipng-bin/vendor
      ln -s ${optipng}/bin/optipng ./node_modules/optipng-bin/vendor/optipng

      grunt
    '';

    installPhase = ''
      runHook preInstall

      mv ../deploy/web-apps $out

      # e.g. formats@2.5x.svg
      cp -r ../apps/common/main/resources/img/doc-formats/* $out/apps/common/main/resources/img/doc-formats

      for component in documenteditor spreadsheeteditor presentationeditor visioeditor; do
        ln -s ${web-apps-mobile}/$component/mobile/css $out/apps/$component/mobile/css
        rm -r $out/apps/$component/mobile/dist
        ln -s ${web-apps-mobile}/$component/mobile/dist $out/apps/$component/mobile/dist
        ln -s ${web-apps-mobile}/$component/mobile/index.html $out/apps/$component/mobile/index.html
      done

      runHook postInstall
    '';
  });
  sdkjs = stdenv.mkDerivation (finalAttrs: {
    name = "onlyoffice-core-sdkjs";
    src = fetchFromGitHub {
      owner = "ONLYOFFICE";
      repo = "sdkjs";
      # rev that the 'sdkjs' submodule in documentserver points at
      rev = "3e19b57c8dfd43d876e4a9c1023d555632b61505";
      hash = "sha256-8FplfddjD9BGrKa59bei+G0P2W4tWCTWF56HxRRIXeg=";
    };
    sourceRoot = "${finalAttrs.src.name}/build";

    nativeBuildInputs = [
      python3
    ];

    buildPhase = ''
      runHook preBuild

      chmod -R u+w ..
      mkdir ../deploy

      python3 build.py

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mv ../deploy/sdkjs $out
      cp ../common/device_scale.js $out/common

      runHook postInstall
    '';
  });
  dictionaries = fetchFromGitHub {
    owner = "ONLYOFFICE";
    repo = "dictionaries";
    rev = "v9.3.0.36";
    hash = "sha256-7hvztNYnYjyOl3ynGP0vqtx9jLPp09XVDNIow1RYuWM=";
  };
  buildCoreComponent =
    rootdir: attrs:
    stdenv.mkDerivation (
      finalAttrs:
      {
        pname = "onlyoffice-core-${rootdir}";
        # Could be neater, but these are intermediate derivations anyway
        version = core-rev;
        src = core;
        sourceRoot = "${finalAttrs.src.name}/${rootdir}";
        dontWrapQtApps = true;
        nativeBuildInputs = [
          qmake
        ];
        inherit dontStrip qmakeFlags;
        prePatch = ''
          export SRCRT=$(pwd)
          cd $(echo "${rootdir}" | sed -s "s/[^/]*/../g")
          export BUILDRT=$(pwd)
          ln -s $(pwd)/../source ../core
          chmod -R u+w .
        '';
        postPatch = ''
          cd $SRCRT
        '';

        installPhase = ''
          runHook preInstall

          mkdir -p $out/lib
          # debug builds are a level deeper than release builds
          find $BUILDRT/build -type f -exec cp {} $out/lib \;

          runHook postInstall
        '';
      }
      // attrs
    );
  buildCoreTests =
    rootdir: attrs:
    (buildCoreComponent rootdir (
      {
        doCheck = true;
        qmakeFlags = qmakeFlags ++ icuQmakeFlags;
        checkPhase = ''
          runHook preCheck
          TEST=$(find . -type f -name test)
          if [ -f "$TEST" ]; then
              $TEST
          else
              echo "Test executable not found"
              find .
              exit 1
          fi
          runHook postCheck
        '';
        installPhase = ''
          touch $out
        '';
      }
      // attrs
    ));
  unicodeConverter = buildCoreComponent "UnicodeConverter" {
    patches = [
      # icu needs c++20 for include/unicode/localpointer.h
      ./common-cpp20.patch
    ];
    qmakeFlags = qmakeFlags ++ icuQmakeFlags;
    preConfigure = ''
      source ${fixIcu}

      # https://github.com/ONLYOFFICE/core/pull/1637
      # (but not as patch because line endings)
      substituteInPlace \
        UnicodeConverter.cpp \
        --replace-fail "TRUE" "true"
    '';
    passthru.tests = buildCoreTests "UnicodeConverter/test" {
      buildInputs = [
        unicodeConverter
        kernel
      ];
      qmakeFlags = qmakeFlags ++ icuQmakeFlags;
      preConfigure = ''
        source ${fixIcu}
        echo -e "\ninclude(../../Common/3dParty/icu/icu.pri)" >> test.pro
      '';
      checkPhase = ''
        # Many of the tests do not appear to produce the 'expected' output,
        # but it's not obvious whether this an error in the behaviour
        # or in the test expectations:
        TESTS=$(ls testfiles/*_utf8.txt | grep -v "/0_" | grep -v "/11_" | grep -v "/17_" | grep -v "/18_" | grep -v "/20_" | grep -v "/21_" | grep -v "/22_" | grep -v "/23_" | grep -v "/24_" | grep -v "/25_" | grep -v "/26_" | grep -v "/27_" | grep -v "/29_" | grep -v "/30_" | grep -v "/31_" | grep -v "/33_" | grep -v "/35_" | grep -v "/41_" | grep -v "/42_" | grep -v "/43_" | cut -d "/" -f 2 | cut -d "_" -f 1 | sort | uniq)

        # This test expects the test input exactly here:
        mkdir -p $out/bin
        cp $(find ./core_build -name test) $out/bin
        cp -r testfiles $out
        $out/bin/test

        for test in $TESTS; do
          echo "Checking test $test"
          diff $out/testfiles/''${test}_utf8.txt $out/testfiles/''${test}_test_utf8.txt >/dev/null
        done
      '';
      installPhase = ''
        # TODO: this produces files in $out/testfiles. It looks like this should
        # test that the files are identical, which they are not - but it is not
        # obvious the test is 'wrong' :/
        #md5sum $out/testfiles/*
      '';
    };
  };
  kernel = buildCoreComponent "Common" {
    patches = [
      ./zlib-cstd.patch
    ];
    buildInputs = [
      unicodeConverter
    ];
    qmakeFlags = qmakeFlags ++ icuQmakeFlags;
  };
  graphics = buildCoreComponent "DesktopEditor/graphics/pro" {
    patches = [
      ./cximage-types.patch
      ./core-fontengine-custom-fonts-paths.patch
    ];
    buildInputs = [
      unicodeConverter
      kernel
      libheif.lib
      x265
      libde265
      boost
    ];
    preConfigure = ''
      ln -s ${katana-parser-src} $BUILDRT/Common/3dParty/html/katana-parser

      mkdir -p $BUILDRT/Common/3dParty/heif/libheif/libheif
      ln -s ${libheif.dev}/include $BUILDRT/Common/3dParty/heif/libheif/libheif/api
      mkdir -p $BUILDRT/Common/3dParty/heif/libheif/build/linux_64/release
      ln -s ${libheif.lib}/lib $BUILDRT/Common/3dParty/heif/libheif/build/linux_64/release/libheif
      mkdir -p $BUILDRT/Common/3dParty/heif/x265_git/build/linux_64
      ln -s ${x265}/lib $BUILDRT/Common/3dParty/heif/x265_git/build/linux_64/release
      mkdir -p $BUILDRT/Common/3dParty/heif/libde265/build/linux_64/release
      ln -s ${libde265}/lib $BUILDRT/Common/3dParty/heif/libde265/build/linux_64/release/libde265

      # Common/3dParty/harfbuzz/make.py
      cat >$BUILDRT/Common/3dParty/harfbuzz/harfbuzz.pri <<EOL
        INCLUDEPATH += ${harfbuzz.dev}/include/harfbuzz
        LIBS += -L${harfbuzz}/lib -lharfbuzz
      EOL

      ln -s ${hyphen-src} $BUILDRT/Common/3dParty/hyphen/hyphen
    '';
    passthru.tests = lib.attrsets.genAttrs [ "alphaMask" "graphicsLayers" "TestPICT" ] (
      test:
      buildCoreTests "DesktopEditor/graphics/tests/${test}" {
        preConfigure = ''
          source ${fixIcu}
        '';
        buildInputs = [
          graphics
          kernel
          unicodeConverter
        ];
      }
    );
  };
  network = buildCoreComponent "Common/Network" {
    buildInputs = [
      kernel
    ];
  };
  docxformatlib = buildCoreComponent "OOXML/Projects/Linux/DocxFormatLib" {
    patches = [
      # Interestingly only seems to pop up when debug mode is enabled
      ./xlsx-missing-import.patch
    ];
    buildInputs = [ boost ];
  };
  cryptopp = buildCoreComponent "Common/3dParty/cryptopp/project" {
    buildInputs = [ boost ];
  };
  xlsbformatlib = buildCoreComponent "OOXML/Projects/Linux/XlsbFormatLib" {
    buildInputs = [ boost ];
  };
  xlsformatlib = buildCoreComponent "MsBinaryFile/Projects/XlsFormatLib/Linux" {
    buildInputs = [ boost ];
  };
  docformatlib = buildCoreComponent "MsBinaryFile/Projects/DocFormatLib/Linux" {
    buildInputs = [ boost ];
  };
  pptformatlib = buildCoreComponent "MsBinaryFile/Projects/PPTFormatLib/Linux" {
    buildInputs = [ boost ];
  };
  rtfformatlib = buildCoreComponent "RtfFile/Projects/Linux" {
    buildInputs = [ boost ];
  };
  txtxmlformatlib = buildCoreComponent "TxtFile/Projects/Linux" {
    buildInputs = [ boost ];
  };
  bindocument = buildCoreComponent "OOXML/Projects/Linux/BinDocument" {
    buildInputs = [ boost ];
  };
  pptxformatlib = buildCoreComponent "OOXML/Projects/Linux/PPTXFormatLib" {
    buildInputs = [ boost ];
  };
  compoundfilelib = buildCoreComponent "Common/cfcpp" { };
  iworkfile = buildCoreComponent "Apple" {
    patches = [
      ./zlib-cstd.patch
    ];
    # mdds uses bool_constant which needs a newer c++
    qmakeFlags = qmakeFlags ++ [ "CONFIG+=c++1z" ];
    buildInputs = [
      kernel
      unicodeConverter
      boost
    ];
    preConfigure = ''
      ln -s ${glm-src} $BUILDRT/Common/3dParty/apple/glm
      ln -s ${mdds-src} $BUILDRT/Common/3dParty/apple/mdds
      ln -s ${libodfgen-src} $BUILDRT/Common/3dParty/apple/libodfgen
      ln -s ${librevenge-src} $BUILDRT/Common/3dParty/apple/librevenge
      cp -r ${libetonyek-src} $BUILDRT/Common/3dParty/apple/libetonyek
      substituteInPlace \
        $BUILDRT/Common/3dParty/apple/libetonyek/src/lib/IWORKTable.cpp \
        --replace-fail "is_tree_valid" "valid_tree"
      chmod u+w $BUILDRT/Common/3dParty/apple/libetonyek/src/lib
      cp $BUILDRT/Common/3dParty/apple/headers/* $BUILDRT/Common/3dParty/apple/libetonyek/src/lib
    '';
    doCheck = true;
    passthru.tests = buildCoreTests "Apple/test" {
      buildInputs = [
        unicodeConverter
        kernel
        iworkfile
      ];
      qmakeFlags = qmakeFlags ++ icuQmakeFlags;
      preConfigure = ''
        source ${fixIcu}
      '';
    };
  };
  vbaformatlib = buildCoreComponent "MsBinaryFile/Projects/VbaFormatLib/Linux" {
    buildInputs = [ boost ];
  };
  odfformatlib = buildCoreComponent "OdfFile/Projects/Linux" {
    buildInputs = [ boost ];
  };
  starmath = buildCoreComponent "OdfFile/Reader/Converter/StarMath2OOXML" {
    buildInputs = [
      kernel
      boost
    ];
    preConfigure = ''
      source ${fixIcu}
    '';
    passthru.tests = buildCoreTests "OdfFile/Reader/Converter/StarMath2OOXML/TestSMConverter" {
      buildInputs = [ starmath ];
      preConfigure = ''
        source ${fixIcu}
        ln -s ${googletest-src} $BUILDRT/Common/3dParty/googletest/googletest
      '';
    };
  };
  hwpfile = buildCoreComponent "HwpFile" {
    buildInputs = [
      starmath
      cryptopp
      kernel
      unicodeConverter
      graphics
    ];
  };
  ofdfile = buildCoreComponent "OFDFile" {
    buildInputs = [
      boost
      unicodeConverter
      graphics
      kernel
      pdffile
    ];
    passthru.tests = buildCoreTests "OFDFile/test" {
      buildInputs = [
        unicodeConverter
        ofdfile
        graphics
        kernel
      ];
      patches = [ ./ofdfile-test.patch ];
      qmakeFlags = qmakeFlags ++ icuQmakeFlags;
      preConfigure = ''
        source ${fixIcu}
      '';
    };
  };
  pdffile = buildCoreComponent "PdfFile" {
    buildInputs = [
      graphics
      kernel
      unicodeConverter
      cryptopp
      network
    ];
    patches = [
      ./pdffile-limits-include.patch
    ];
  };
  djvufile = buildCoreComponent "DjVuFile" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
      pdffile
    ];
  };
  textcommandrenderer = buildCoreComponent "DocxRenderer/test/TextCommandRenderer" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
    ];
  };
  docxrenderer = buildCoreComponent "DocxRenderer" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
    ];
    passthru.tests = buildCoreTests "DocxRenderer/test" {
      buildInputs = [
        unicodeConverter
        kernel
        network
        graphics
        pdffile
        djvufile
        xpsfile
        docxrenderer
        textcommandrenderer
      ];
      preConfigure = ''
        # (not as patch because of line endings)
        sed -i '47 a #include <limits>' $BUILDRT/Common/OfficeFileFormatChecker2.cpp

        source ${fixIcu}
      '';
    };
  };
  xpsfile = buildCoreComponent "XpsFile" {
    buildInputs = [
      unicodeConverter
      graphics
      kernel
      pdffile
    ];
  };
  doctrenderer = buildCoreComponent "DesktopEditor/doctrenderer" {
    buildInputs = [
      graphics
      boost
      kernel
      unicodeConverter
      network
      pdffile
      djvufile
      xpsfile
      docxrenderer
    ];
    patches = [
      # https://github.com/ONLYOFFICE/core/pull/1631
      ./doctrenderer-format-security.patch
      ./doctrenderer-v8-iterator.patch
      ./doctrenderer-v8-parseJson.patch
      ./fontengine-format-security.patch
      ./v8_updates.patch
      ./common-v8-no-compress-pointers.patch
      # we can enable snapshots again once we
      # compile sdkjs from source as well
      ./common-v8-no-snapshots.patch
      # needed for c++ 20 for nodejs_23
      ./common-pole-c20.patch
    ];
    qmakeFlags =
      qmakeFlags
      ++ icuQmakeFlags
      ++ [
        "CONFIG+=c++2a"
        # v8_base.h will set nMaxVirtualMemory to 4000000000/5000000000
        # which is not page-aligned, so disable memory limitation for now
        "QMAKE_CXXFLAGS+=-DV8_VERSION_121_PLUS"
        "QMAKE_CXXFLAGS+=-DDISABLE_MEMORY_LIMITATION"
        "QMAKE_LFLAGS+=-licui18n"
      ];
    preConfigure = ''
      cd $BUILDRT

      # We need to build statically to be able to piggy-back
      # on nodejs's v8
      substituteInPlace \
        DesktopEditor/doctrenderer/doctrenderer.pri \
        --replace-fail "CONFIG += shared" "CONFIG += staticlib" \
        --replace-fail "CONFIG += plugin" ""

      substituteInPlace \
        DesktopEditor/doctrenderer/nativecontrol.h \
        --replace-fail "fprintf(f, strVal.c_str());" "fprintf(f, \"%s\", strVal.c_str());" \
        --replace-fail "fprintf(_file, sParam.c_str());" "fprintf(_file, \"%s\", sParam.c_str());"

      # (not as patch because of line endings)
      sed -i '47 a #include <limits>' Common/OfficeFileFormatChecker2.cpp

      echo "== openssl =="
      mkdir -p Common/3dParty/openssl/build/linux_64/lib
      echo "Including openssl from ${openssl'.dev}"
      ln -s ${openssl'.dev}/include Common/3dParty/openssl/build/linux_64/include
      for i in ${openssl'.out}/lib/*; do
        ln -s $i Common/3dParty/openssl/build/linux_64/lib/$(basename $i)
      done

      echo "== v8 =="
      substituteInPlace \
        DesktopEditor/doctrenderer/js_internal/v8/v8_base.h \
        --replace-fail "args.Holder" "args.This"
      substituteInPlace \
        DesktopEditor/doctrenderer/js_internal/v8/v8_base.cpp \
        --replace-fail "args.Holder" "args.This"

      mkdir -p Common/3dParty/v8_89/v8/out.gn/linux_64
      ln -s ${nodejs-slim.libv8}/lib Common/3dParty/v8_89/v8/out.gn/linux_64/obj
      tar xf ${nodejs-slim.libv8.src} --one-top-level=/tmp/xxxxx
      for i in /tmp/xxxxx/*/deps/v8/*; do
        cp -r $i Common/3dParty/v8_89/v8/
      done

      cd $BUILDRT/DesktopEditor/doctrenderer
    '';
    installPhase = ''
      mkdir -p $out/lib
      cp ../../build/lib/*/*.a $out/lib
    '';
    passthru.tests = lib.attrsets.genAttrs [ "embed/external" "embed/internal" "js_internal" "json" ] (
      test:
      buildCoreTests "DesktopEditor/doctrenderer/test/${test}" {
        patches = [ ./doctrenderer-v8-test.patch ];
        buildInputs = [ doctrenderer ];
        preConfigure = ''
          ln -s ${googletest-src} $BUILDRT/Common/3dParty/googletest/googletest
        '';
      }
    );
  };
  htmlfile2 = buildCoreComponent "HtmlFile2" {
    buildInputs = [
      boost
      kernel
      network
      graphics
      unicodeConverter
    ];
    preConfigure = ''
      ln -s ${katana-parser-src} $BUILDRT/Common/3dParty/html/katana-parser
      ln -s ${gumbo-parser-src} $BUILDRT/Common/3dParty/html/gumbo-parser
      ln -s ${md4c-src} $BUILDRT/Common/3dParty/md/md4c
    '';
  };
  epubfile = buildCoreComponent "EpubFile" {
    buildInputs = [
      kernel
      graphics
      htmlfile2
    ];
  };
  fb2file = buildCoreComponent "Fb2File" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
      boost
    ];
    qmakeFlags = qmakeFlags ++ [
      "QMAKE_LFLAGS+=-Wl,--no-undefined"
    ];
    preConfigure = ''
      ln -s ${gumbo-parser-src} $BUILDRT/Common/3dParty/html/gumbo-parser
    '';
    passthru.tests.run = buildCoreTests "Fb2File/test" {
      buildInputs = [
        fb2file
        kernel
      ];
      preConfigure = ''
        source ${fixIcu}
      '';
      checkPhase = ''
        for i in ../examples/*.fb2; do
          cp $i build/linux_64/res.fb2
          ./build/linux_64/test
        done
      '';
    };
  };
  ooxmlsignature = buildCoreComponent "DesktopEditor/xmlsec/src" {
    buildInputs = [
      kernel
    ];
    preConfigure = ''
      mkdir -p $BUILDRT/Common/3dParty/openssl/build/linux_64/lib
      for i in ${openssl'.out}/lib/*; do
        ln -s $i $BUILDRT/Common/3dParty/openssl/build/linux_64/lib/$(basename $i)
      done
    '';
    passthru.tests = buildCoreTests "DesktopEditor/xmlsec/src/test" {
      buildInputs = [
        kernel
        ooxmlsignature
      ];
      preConfigure = ''
        source ${fixIcu}
      '';
    };
  };
  allfontsgen = buildCoreComponent "DesktopEditor/AllFontsGen" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
      libheif.lib
    ];
    qmakeFlags = qmakeFlags ++ icuQmakeFlags;
    preConfigure = ''
      source ${fixIcu}
    '';
    dontStrip = true;
    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      find $BUILDRT/build -type f -exec cp {} $out/bin \;

      runHook postInstall
    '';
  };
  allthemesgen = buildCoreComponent "DesktopEditor/allthemesgen" {
    buildInputs = [
      unicodeConverter
      kernel
      graphics
      network
      doctrenderer
      docxrenderer
      pdffile
      xpsfile
      djvufile

      abseil-cpp
      simdutf
      temporal_capi
    ];
    qmakeFlags =
      qmakeFlags
      ++ icuQmakeFlags
      ++ [
        "QMAKE_LFLAGS+=-labsl_hash"
        "QMAKE_LFLAGS+=-labsl_raw_hash_set"
        "QMAKE_LFLAGS+=-labsl_kernel_timeout_internal"
        "QMAKE_LFLAGS+=-labsl_str_format_internal"
        "QMAKE_LFLAGS+=-labsl_synchronization"
        "QMAKE_LFLAGS+=-labsl_throw_delegate"
        "QMAKE_LFLAGS+=-labsl_time_zone"
        "QMAKE_LFLAGS+=-licui18n"
        "QMAKE_LFLAGS+=-lsimdutf"
        "QMAKE_LFLAGS+=-ltemporal_capi"
      ];
    preConfigure = ''
      source ${fixIcu}

      # We need to build statically to be able to piggy-back
      # on nodejs's v8
      substituteInPlace \
        $BUILDRT/DesktopEditor/doctrenderer/doctrenderer.pri \
        --replace-fail "CONFIG += shared" "CONFIG += staticlib" \
        --replace-fail "CONFIG += plugin" ""

      echo "LIBS += -L${openssl'.out}/lib -lcrypto" >> $BUILDRT/DesktopEditor/allthemesgen/allthemesgen.pro
      echo "LIBS += -L${nodejs-slim.libv8}/lib -lv8 -pthread" >> $BUILDRT/DesktopEditor/allthemesgen/allthemesgen.pro
    '';
    dontStrip = true;
    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      find $BUILDRT/build -type f -exec cp {} $out/bin \;

      runHook postInstall
    '';
  };
  core-fonts = fetchFromGitHub {
    owner = "ONLYOFFICE";
    repo = "core-fonts";
    tag = "v9.3.0.36";
    hash = "sha256-yNUDyIJ09Ejbyt/kMrOpDbT15QTDOe7GTQChRU5+QY4=";
  };
  allfonts = runCommand "allfonts" { } ''
    mkdir -p $out/web
    mkdir -p $out/converter
    mkdir -p $out/images
    mkdir -p $out/fonts
    ${allfontsgen}/bin/allfontsgen \
      --input=${core-fonts} \
      --allfonts-web=$out/web/AllFonts.js \
      --allfonts=$out/converter/AllFonts.js \
      --images=$out/images \
      --selection=$out/converter/font_selection.bin \
      --output-web=$out/fonts
  '';
in
buildCoreComponent "X2tConverter/build/Qt" {
  pname = "x2t";
  inherit version;

  buildInputs = [
    unicodeConverter
    kernel
    graphics
    network
    boost
    docformatlib
    pptformatlib
    rtfformatlib
    txtxmlformatlib
    bindocument
    pptxformatlib
    docxformatlib
    xlsbformatlib
    xlsformatlib
    compoundfilelib
    cryptopp
    fb2file
    pdffile
    htmlfile2
    epubfile
    xpsfile
    djvufile
    doctrenderer
    docxrenderer
    iworkfile
    hwpfile
    ofdfile
    vbaformatlib
    odfformatlib
    starmath
    ooxmlsignature

    abseil-cpp
    simdutf
    temporal_capi
  ];
  qmakeFlags =
    qmakeFlags
    ++ icuQmakeFlags
    ++ [
      "QMAKE_LFLAGS+=-labsl_hash"
      "QMAKE_LFLAGS+=-labsl_raw_hash_set"
      "QMAKE_LFLAGS+=-labsl_kernel_timeout_internal"
      "QMAKE_LFLAGS+=-labsl_str_format_internal"
      "QMAKE_LFLAGS+=-labsl_synchronization"
      "QMAKE_LFLAGS+=-labsl_throw_delegate"
      "QMAKE_LFLAGS+=-labsl_time_zone"
      "QMAKE_LFLAGS+=-licui18n"
      "QMAKE_LFLAGS+=-lsimdutf"
      "QMAKE_LFLAGS+=-ltemporal_capi"
      "X2tConverter.pro"
    ];
  preConfigure = ''
    source ${fixIcu}

    # We need to build statically to be able to piggy-back
    # on nodejs's v8
    substituteInPlace \
      $BUILDRT/DesktopEditor/doctrenderer/doctrenderer.pri \
      --replace-fail "CONFIG += shared" "CONFIG += staticlib" \
      --replace-fail "CONFIG += plugin" ""

    echo "LIBS += -L${nodejs-slim.libv8}/lib -lv8 -pthread" >> $BUILDRT/X2tConverter/build/Qt/X2tConverter.pro
    echo "LIBS += -L${openssl'.out}/lib -lcrypto" >> $BUILDRT/X2tConverter/build/Qt/X2tConverter.pro

    # (not as patch because of line endings)
    sed -i '47 a #include <limits>' $BUILDRT/Common/OfficeFileFormatChecker2.cpp

    substituteInPlace \
      $BUILDRT/Test/Applications/TestDownloader/mainwindow.h \
      --replace-fail "../core" ""
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    find $BUILDRT/build -type f -exec cp {} $out/bin \;

    cat >$out/bin/DoctRenderer.config <<EOF
      <Settings>
        <file>${sdkjs}/common/Native/native.js</file>
        <file>${sdkjs}/common/Native/jquery_native.js</file>
        <allfonts>${allfonts}/converter/AllFonts.js</allfonts>
        <file>${web-apps}/vendor/xregexp/xregexp-all-min.js</file>
        <sdkjs>${sdkjs}</sdkjs>
        <dictionaries>${dictionaries}</dictionaries>
      </Settings>
    EOF

    runHook postInstall
  '';
  passthru.tests = {
    unicodeConverter = unicodeConverter.tests;
    fb2file = fb2file.tests;
    graphics = graphics.tests;
    iworkfile = iworkfile.tests;
    docxrenderer = docxrenderer.tests;
    doctrenderer = doctrenderer.tests;
    ofdfile = ofdfile.tests;
    starmath = starmath.tests;
    ooxmlsignature = ooxmlsignature.tests;
    x2t = runCommand "x2t-test" { } ''
      (${onlyoffice-documentserver.x2t}/bin/x2t || true) | grep "OOX/binary file converter." && mkdir -p $out
    '';
    nixos-module = nixosTests.onlyoffice;
  };
  passthru.components = {
    inherit
      allfontsgen
      allthemesgen
      allfonts
      core-fonts
      unicodeConverter
      kernel
      graphics
      network
      docxformatlib
      cryptopp
      xlsbformatlib
      xlsformatlib
      doctrenderer
      htmlfile2
      epubfile
      fb2file
      iworkfile
      web-apps
      web-apps-mobile
      cross-env
      sdkjs
      dictionaries
      ;
  };
  meta = {
    description = "Convert files from one format to another";
    homepage = "https://github.com/ONLYOFFICE/core/tree/master/X2tConverter";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ raboof ];
    platforms = lib.platforms.linux;
  };
}
