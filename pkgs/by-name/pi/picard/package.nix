{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  fetchpatch,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchpatch,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  gettext,
  qt6,
  wrapGAppsHook3,

  gst_all_1,
  chromaprint,

  writableTmpDirAsHomeHook,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "picard";
  version = "3.0.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "metabrainz";
    repo = "picard";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-vm4YUEF9CekhbHImKx9sYvVSQsEm0Iuq+MyV2uRdUJE=";
  };
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  patches = [
    # A manual backport of:
    # https://github.com/metabrainz/picard/pull/3634
    ./pyobjc-13.patch
  ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    gettext
    qt6.wrapQtAppsHook
    python3Packages.setuptools
    wrapGAppsHook3
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtmultimedia
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
  ]
  ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform qt6.qtwayland) [
    qt6.qtwayland
  ];

  dependencies = [
    chromaprint # Not strictly required, but added for fpcalc in the wrapper
  ]
  ++ (
    with python3Packages;
    [
      charset-normalizer
      discid
      markdown
      mutagen
      pyjwt
      pyqt6
      pygit2
      pyyaml
      tomlkit
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      pyobjc-core
      pyobjc-framework-Cocoa
      pyobjc-framework-MediaPlayer
    ]
  );

  # Not reporting any of these issues upstream since they are all caused by
  # the restricted darwin build sandbox (no real $HOME, no access to
  # /var/empty/Library, no SetFile utility), not by picard itself.
  disabledTests = lib.optionals stdenv.hostPlatform.isDarwin [
    "_macos"
    "TestListenQueue"
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
    writableTmpDirAsHomeHook
  ];
  doCheck = true;

  env = {
    # pygit2 needs this to initialize its TLS settings, otherwise importing
    # it fails during the tests; also baked into the wrapper below for
    # runtime, and for versionCheckHook.
    inherit (python3Packages.pygit2) SSL_CERT_FILE;
  };

  # In order to spare double wrapping, we use:
  dontWrapGApps = true;
  dontWrapQt = true;
  preFixup = ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  ''
  + lib.optionalString (lib.meta.availableOn stdenv.hostPlatform qt6.qtwayland) ''
    makeWrapperArgs+=(--prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$GST_PLUGIN_SYSTEM_PATH_1_0")
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "release-(.*)"
    ];
  };

  meta = {
    homepage = "https://picard.musicbrainz.org";
    changelog = "https://picard.musicbrainz.org/changelog";
    description = "Official MusicBrainz tagger";
    mainProgram = "picard";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
