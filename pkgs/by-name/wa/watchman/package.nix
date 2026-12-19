{
  lib,
  stdenv,

  fetchFromGitHub,

  cmake,
  ninja,
  pkg-config,
  rustc,
  cargo,
  rustPlatform,
  ensureNewerSourcesForZipFilesHook,

  pcre2,
  openssl,
  gflags,
  glog,
  libevent,
  edencommon,
  folly,
  fizz,
  wangle,
  fbthrift,
  fb303,
  cpptoml,

  gtest,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "watchman";
  version = "2026.07.27.00";

  src = fetchFromGitHub {
    owner = "meta";
    repo = "watchman";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cfx0hRsWDq6NTr8QvnLt/LsZ4Ja8d3lejUSgzsockp4=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    rustc
    cargo
    rustPlatform.cargoSetupHook
    ensureNewerSourcesForZipFilesHook
  ];

  buildInputs = [
    pcre2
    openssl
    gflags
    glog
    libevent
    edencommon
    folly
    fizz
    wangle
    fbthrift
    fb303
    cpptoml
  ];

  checkInputs = [
    gtest
  ];

  cmakeFlags = [
    (lib.cmakeBool "CMAKE_INSTALL_RPATH_USE_LINK_PATH" true)
    # If we want to have one watchman per system, we need to have the state in
    # $HOME for reliability in face of differing TMPDIR values.
    # https://github.com/meta/watchman/issues/1092
    (lib.cmakeBool "WATCHMAN_USE_XDG_STATE_HOME" true)

    (lib.cmakeFeature "WATCHMAN_VERSION_OVERRIDE" finalAttrs.version)
  ];

  cargoRoot = "watchman/cli";

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
  };

  doCheck = true;

  # fmt v12.2.0 changed the definition of its fmt/core.h header to no longer
  # include fmt/format.h, so we must pull that one in instead. vendored from
  # https://github.com/meta/watchman/pull/1348 with a small modification to
  # the surrounding context in watchman/watcher/eden.cpp to avoid the changes
  # in 542ccb794647fe7bdeb59db8f54cd434db42bd30.
  patches = [ ./fmt-12.2.0-format-header.patch ];

  postPatch = ''
    patchShebangs .

    cp ${finalAttrs.cargoDeps.lockFile} ${finalAttrs.cargoRoot}/Cargo.lock

    # The build system looks for `/usr/bin/python3`. It falls back
    # gracefully if it’s not found, but let’s dodge the potential
    # reproducibility risk for unsandboxed Darwin.
    substituteInPlace CMakeLists.txt \
      --replace-fail /usr/bin /var/empty

  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Watches files and takes action when they change";
    homepage = "https://facebook.github.io/watchman";
    maintainers = with lib.maintainers; [
      kylesferrazza
      emily
      techknowlogick
      lf-
    ];
    mainProgram = "watchman";
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
  };
})
