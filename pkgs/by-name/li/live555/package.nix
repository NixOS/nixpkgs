{
  buildPackages,
  cctools,
  fetchurl,
  lib,
  live555,
  openssl,
  runCommand,
  stdenv,
  writeScript,

  # tests
  vlc,
}:
let
  isStatic = stdenv.hostPlatform.isStatic;
in

stdenv.mkDerivation (finalAttrs: {
  pname = "live555";
  version = "2026.12.04";

  src = fetchurl {
    urls = [
      "https://download.live555.com/live.${finalAttrs.version}.tar.gz"
      "https://src.rrz.uni-hamburg.de/files/src/live555/live.${finalAttrs.version}.tar.gz"
      "https://download.videolan.org/contrib/live555/live.${finalAttrs.version}.tar.gz"
      "mirror://sourceforge/slackbuildsdirectlinks/live.${finalAttrs.version}.tar.gz"
    ];
    hash = "sha256-3jgtEnAHajtcvyeVTZkGCbVJheiH9Bd/cXIGSvqkaIg=";
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ];

  buildInputs = [
    openssl
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "C_COMPILER=$(CC)"
    "CPLUSPLUS_COMPILER=$(CXX)"
    "LINK=$(CXX) -o "
    "LIBRARY_LINK=${if isStatic then "$(AR) cr " else "$(CC) -o "}"
  ];

  strictDeps = true;

  enableParallelBuilding = true;

  # required for whitespaces in makeFlags
  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace config.macosx-catalina \
      --replace '/usr/lib/libssl.46.dylib' "${lib.getLib openssl}/lib/libssl.dylib" \
      --replace '/usr/lib/libcrypto.44.dylib' "${lib.getLib openssl}/lib/libcrypto.dylib"
    # Honour CPPFLAGS/CFLAGS/CXXFLAGS on Darwin, like the Linux configs do
    sed -i -E \
      -e 's/^(C_FLAGS\s*=.*)$/\1 $(CPPFLAGS) $(CFLAGS)/' \
      -e 's/^(CPLUSPLUS_FLAGS\s*=.*)$/\1 $(CPPFLAGS) $(CXXFLAGS)/' \
      config.macosx-*
    sed -i -e 's|/bin/rm|rm|g' genMakefiles
    sed -i \
      -e 's/$(INCLUDES) -I. -O2 -DSOCKLEN_T/$(INCLUDES) -I. -O2 -I. -fPIC -DRTSPCLIENT_SYNCHRONOUS_INTERFACE=1 -DSOCKLEN_T/g' \
      config.linux
  ''
  # condition from icu/base.nix
  +
    lib.optionalString
      (lib.elem stdenv.hostPlatform.libc [
        "glibc"
        "musl"
      ])
      ''
        substituteInPlace liveMedia/include/Locale.hh \
          --replace '<xlocale.h>' '<locale.h>'
      '';

  configurePhase =
    let
      platform =
        if stdenv.hostPlatform.isLinux then
          if isStatic then "linux" else "linux-with-shared-libraries"
        else if stdenv.hostPlatform.isDarwin then
          "macosx-catalina"
        else
          throw "Unsupported platform: ${stdenv.hostPlatform.system}";
    in
    ''
      runHook preConfigure

      ./genMakefiles ${platform}

      runHook postConfigure
    '';

  doInstallCheck = true;
  installCheckPhase = ''
    if ! ($out/bin/openRTSP || :) 2>&1 | grep -q "Usage: "; then
      echo "Executing example program failed" >&2
      exit 1
    else
      echo "Example program executed successfully"
    fi
  '';

  passthru.tests =
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    {
      # The installCheck phase above cannot be ran in cross-compilation scenarios,
      # therefore the passthru test
      run-test-prog = runCommand "live555-run-test-prog" { } ''
        if ! (${emulator} ${live555}/bin/openRTSP || :) 2>&1 | grep -q "Usage: "; then
          echo "Executing example program failed" >&2
          exit 1
        else
          echo "Example program executed successfully"
          touch $out
        fi
      '';

      inherit vlc;
    };

  passthru.updateScript = writeScript "update-live555" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p curl common-updater-scripts
    set -euo pipefail

    # download.live555.com only hosts the latest release, so take the version
    # from the tarball published there rather than from the changelog, which
    # can list a release before its tarball is available.
    new_version="$(curl -fsSL https://download.live555.com/ |
      { grep -oE 'live\.[0-9]{4}\.[0-9]{2}\.[0-9]{2}\.tar\.gz' || true; } |
      sed -E 's/^live\.(.*)\.tar\.gz$/\1/' | sort -uV | tail -n1)"
    if [[ ! "$new_version" =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]{2}$ ]]; then
      echo "update-live555: could not determine the latest version" >&2
      exit 1
    fi
    update-source-version live555 "$new_version"
  '';

  meta = {
    homepage = "http://www.live555.com/liveMedia/";
    description = "Set of C++ libraries for multimedia streaming, using open standard protocols (RTP/RTCP, RTSP, SIP)";
    changelog = "https://download.live555.com/changelog.txt";
    license = lib.licenses.lgpl21Plus;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    # last successful hydra build on darwin was in 2025
    broken = stdenv.hostPlatform.isDarwin;
  };
})
