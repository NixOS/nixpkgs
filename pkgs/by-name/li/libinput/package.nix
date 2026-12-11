{
  lib,
  stdenv,
  fetchFromGitLab,
  gitUpdater,
  pkg-config,
  meson,
  ninja,
  libevdev,
  mtdev,
  udev,
  wacomSupport ? stdenv.hostPlatform.isLinux,
  libwacom,
  documentationSupport ? false,
  doxygen,
  graphviz-nox,
  runCommand,
  eventGUISupport ? false,
  cairo,
  glib,
  gtk3,
  luaSupport ? true,
  lua5_4,
  testsSupport ? false,
  check,
  valgrind,
  python3,
  nixosTests,
  wayland-scanner,
  udevCheckHook,
  epoll-shim,
  libudev-devd,
}:

let
  sphinx-build =
    let
      env = python3.withPackages (
        pp: with pp; [
          sphinx
          recommonmark
          sphinx-rtd-theme
        ]
      );
    in
    # Expose only the sphinx-build binary to avoid contaminating
    # everything with Sphinx’s Python environment.
    runCommand "sphinx-build" { } ''
      mkdir -p "$out/bin"
      ln -s "${env}/bin/sphinx-build" "$out/bin"
    '';
in

stdenv.mkDerivation (finalAttrs: {
  pname = "libinput";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.31.3";
=======
<<<<<<< HEAD
  version = "1.31.3";
=======
  version = "1.33.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.33.0";
=======
  version = "1.31.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  outputs = [
    "bin"
    "out"
    "dev"
  ];

  propagatedBuildOutputs = [ "out" ];

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "libinput";
    repo = "libinput";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-2l+YGD1AFTwJRouMg0d3nQX+2me6A4yOB4g2WE2H//g=";
=======
<<<<<<< HEAD
    hash = "sha256-2l+YGD1AFTwJRouMg0d3nQX+2me6A4yOB4g2WE2H//g=";
=======
    hash = "sha256-4LJv98JW2UUfFpukn4L47Kt+DXb3pa8uSzew8k2uo1k=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-4LJv98JW2UUfFpukn4L47Kt+DXb3pa8uSzew8k2uo1k=";
=======
    hash = "sha256-2l+YGD1AFTwJRouMg0d3nQX+2me6A4yOB4g2WE2H//g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
    udevCheckHook
  ]
  ++ lib.optionals documentationSupport [
    doxygen
    graphviz-nox
    sphinx-build
  ];

  buildInputs = [
    libevdev
    mtdev
    (python3.withPackages (
      pp: with pp; [
        pp.libevdev # already in scope
        pyudev
        pyyaml
        setuptools
      ]
    ))
  ]
  ++ lib.optionals stdenv.hostPlatform.isFreeBSD [
    epoll-shim
  ]
  ++ lib.optionals wacomSupport [
    libwacom
  ]
  ++ lib.optionals luaSupport [
    lua5_4
  ]
  ++ lib.optionals eventGUISupport [
    # GUI event viewer
    cairo
    glib
    gtk3
    wayland-scanner
  ];

  propagatedBuildInputs =
    lib.optional stdenv.hostPlatform.isLinux udev
    ++ lib.optional stdenv.hostPlatform.isFreeBSD libudev-devd;

  nativeCheckInputs = [
    check
    valgrind
  ];

  mesonFlags = [
    (lib.mesonBool "documentation" documentationSupport)
    (lib.mesonBool "debug-gui" eventGUISupport)
    (lib.mesonBool "tests" testsSupport)
    (lib.mesonBool "libwacom" wacomSupport)
    (lib.mesonEnable "lua-plugins" luaSupport)
    "--sysconfdir=/etc"
    "--libexecdir=${placeholder "bin"}/libexec"
  ]
  ++ lib.optionals stdenv.hostPlatform.isBSD [
    (lib.mesonOption "epoll-dir" epoll-shim)
  ];

  doCheck = testsSupport && stdenv.hostPlatform == stdenv.buildPlatform;

  doInstallCheck = true;

  postPatch = ''
    patchShebangs \
      test/symbols-leak-test \
      test/check-leftover-udev-rules.sh \
      test/helper-copy-and-exec-from-tmp.sh

    # Don't create an empty directory under /etc.
    sed -i "/install_emptydir(dir_etc \/ 'libinput')/d" meson.build
  '';

  __structuredAttrs = true;

  passthru = {
    tests = {
      libinput-module = nixosTests.libinput;
    };
    updateScript = gitUpdater {
      patchlevel-unstable = true;
    };
  };

  meta = {
    description = "Handles input devices in Wayland compositors and provides a generic X.Org input driver";
    mainProgram = "libinput";
    homepage = "https://www.freedesktop.org/wiki/Software/libinput/";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
    teams = [ lib.teams.freedesktop ];
    changelog = "https://gitlab.freedesktop.org/libinput/libinput/-/releases/${finalAttrs.src.tag}";
    badPlatforms = [
      # Mandatory shared library.
      lib.systems.inspect.platformPatterns.isStatic
    ];
  };
})
