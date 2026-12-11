{
  lib,
  stdenv,
  fetchpatch,
  fetchFromGitHub,
  makeWrapper,
  cmake,
  ninja,
  pkg-config,
  perl,
  bash,
  xdg-utils,
  zip,
  unzip,
  gzip,
  bzip2,
  gnutar,
<<<<<<< HEAD
<<<<<<< HEAD
  _7zz,
=======
<<<<<<< HEAD
  _7zz,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  _7zz,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  xz,
  nix-update-script,

  # Backend options
  withTTYX ? true,
  libx11,
  withGUI ? true,
  wxwidgets_3_2,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  withUCD ? true,
  libuchardet,

  # Plugins (all are enabled by default)
  withColorer ? true,
  spdlog,
  libxml2,
  withMultiArc ? true,
  libarchive,

  withNetRocks ? true,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  withSDL ? false, # SDL GUI (testing), disabled by default
  SDL2,
  harfbuzz,
  fontconfig,
  libxft,

  # Dependencies for plugins (enabled by default)
  # UCD
  libuchardet,

  # Colorer
  spdlog,
  libxml2,

  # MultiArc
  libarchive,

  # NetRocks
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  withUCD ? true,
  libuchardet,

  # Plugins (all are enabled by default)
  withColorer ? true,
  spdlog,
  libxml2,
  withMultiArc ? true,
  libarchive,

  withNetRocks ? true,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  openssl,
  libssh,
  samba,
  libnfs,
  neon,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  withPython ? false,
  python3Packages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "far2l";
  version = "2.9.1-unstable-2026-10-27";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  gnutls,
  libtasn1,
  p11-kit,

  # ImageViewer
  imagemagick,
  ffmpeg,

  # ADB
  android-tools,

  # MTP
  libmtp,
  libusb1,

  # GitGutter
  git,

  # Arclite
  _7zz,

  plugins ? [
    "ucd"
    "colorer"
    "multiarc"
    "netrocks"
    "imageviewer"
    "adb"
    "mtp"
    "gitgutter"
    "arclite"
    "align"
    "autowrap"
    "truncate"
    "calc"
    "compare"
    "drawline"
    "editcase"
    "editorcomp"
    "filecase"
    "incsrch"
    "inside"
    "simpleindent"
    "tmppanel"
    "hexitor"
    "openwith"
    "edsort"
    "memo"
    "jumpword"
    "transformer"
  ],
  python3Packages,
}:

let
  supportedPlugins = [
    "ucd"
    "colorer"
    "multiarc"
    "netrocks"
    "aws"
    "imageviewer"
    "adb"
    "mtp"
    "gitgutter"
    "arclite"
    "align"
    "autowrap"
    "truncate"
    "calc"
    "compare"
    "drawline"
    "editcase"
    "editorcomp"
    "farftp"
    "filecase"
    "incsrch"
    "inside"
    "simpleindent"
    "tmppanel"
    "hexitor"
    "openwith"
    "edsort"
    "memo"
    "python"
    "jumpword"
    "transformer"
  ];
  pluginSpecificBuildInputs =
    plugin:
    [ ]
    ++ lib.optional (plugin == "ucd") libuchardet
    ++ lib.optionals (plugin == "colorer") [
      spdlog
      libxml2
    ]
    ++ lib.optionals (plugin == "multiarc") [
      libarchive
    ]
    ++ lib.optionals (plugin == "netrocks") [
      openssl
      libssh
      libnfs
      neon
      gnutls
      libtasn1
      p11-kit
    ]
    # Samba support is broken on Darwin
    # https://github.com/elfmz/far2l/issues/3068
    ++ lib.optional (plugin == "netrocks" && !stdenv.hostPlatform.isDarwin) samba
    ++ lib.optionals (plugin == "imageviewer") [
      imagemagick
      ffmpeg
    ]
    ++ lib.optional (plugin == "adb") android-tools
    ++ lib.optional (plugin == "gitgutter") git
    ++ lib.optionals (plugin == "mtp") [
      libmtp
      libusb1
    ]
    ++ lib.optionals (plugin == "python") (
      with python3Packages;
      [
        python
        cffi
        debugpy
        pcpp
      ]
    );
  pluginSpecificCmakeBool =
    enable: plugin:
    if plugin == "ucd" then
      (lib.cmakeBool "USEUCD" enable)
    else if plugin == "aws" then
      (lib.cmakeBool "NR_AWS" enable)
    else
      (lib.cmakeBool (lib.toUpper plugin) enable);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "far2l";
  version = "2.9.1-unstable-2026-12-14";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  withPython ? false,
  python3Packages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "far2l";
  version = "2.9.1-unstable-2026-10-27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "elfmz";
    repo = "far2l";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "1bd345fe9708f94e03209bd443c2ca2303b39c25";
    hash = "sha256-0898sWltJcgupef3xvazb6e2z9s/XrS8z1XRtdGsXzM=";
=======
<<<<<<< HEAD
    rev = "1bd345fe9708f94e03209bd443c2ca2303b39c25";
    hash = "sha256-0898sWltJcgupef3xvazb6e2z9s/XrS8z1XRtdGsXzM=";
=======
    rev = "17c70216e32a8fef2147c53f6676d7ab54b35d26";
    hash = "sha256-hlO+0WJTLn/ULciNGlFvQ7vOJjHOFEKMsy5peHbryfc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "17c70216e32a8fef2147c53f6676d7ab54b35d26";
    hash = "sha256-hlO+0WJTLn/ULciNGlFvQ7vOJjHOFEKMsy5peHbryfc=";
=======
    rev = "1bd345fe9708f94e03209bd443c2ca2303b39c25";
    hash = "sha256-0898sWltJcgupef3xvazb6e2z9s/XrS8z1XRtdGsXzM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    perl
    makeWrapper
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    bash
  ]
  ++ lib.optional withTTYX libx11
  ++ lib.optional withGUI wxwidgets_3_2
  ++ lib.optional withUCD libuchardet
  ++ lib.optionals withColorer [
    spdlog
    libxml2
  ]
  ++ lib.optionals withMultiArc [
    libarchive
  ]
  ++ lib.optionals withNetRocks [
    openssl
    libssh
    libnfs
    neon
  ]
  ++ lib.optional (withNetRocks && !stdenv.hostPlatform.isDarwin) samba # broken on darwin
  ++ lib.optionals withPython (
    with python3Packages;
    [
      python
      cffi
      debugpy
      pcpp
    ]
  );
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  checkPluginsValid =
    let
      diffLists = lib.lists.subtractLists supportedPlugins plugins;
      withNetRocks = builtins.elem "netrocks" plugins;
      withAWS = builtins.elem "aws" plugins;
    in
    if diffLists != [ ] then
      builtins.throw "Unsupported plugin: ${builtins.elemAt diffLists 0}"
    else if withAWS && !withNetRocks then
      builtins.throw "AWS plugin must be built only with NetRocks"
    else
      "";

  buildInputs =
    lib.optionals withSDL [
      SDL2
      harfbuzz
      fontconfig
      libxft
    ]
    # TTYX backend
    ++ lib.optional withTTYX libx11
    # WxWidgets backend
    ++ lib.optional withGUI wxwidgets_3_2
    # Plugins dependencies
    ++ lib.concatMap pluginSpecificBuildInputs plugins;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildInputs = [
    bash
  ]
  ++ lib.optional withTTYX libx11
  ++ lib.optional withGUI wxwidgets_3_2
  ++ lib.optional withUCD libuchardet
  ++ lib.optionals withColorer [
    spdlog
    libxml2
  ]
  ++ lib.optionals withMultiArc [
    libarchive
  ]
  ++ lib.optionals withNetRocks [
    openssl
    libssh
    libnfs
    neon
  ]
  ++ lib.optional (withNetRocks && !stdenv.hostPlatform.isDarwin) samba # broken on darwin
  ++ lib.optionals withPython (
    with python3Packages;
    [
      python
      cffi
      debugpy
      pcpp
    ]
  );
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  postPatch = ''
    chmod +x far2l/bootstrap/*.sh
    patchShebangs far2l/bootstrap/view.sh
  '';

  cmakeFlags = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    (lib.cmakeBool "TTYX" withTTYX)
    (lib.cmakeBool "USEWX" withGUI)
    (lib.cmakeBool "USEUCD" withUCD)
    (lib.cmakeBool "COLORER" withColorer)
    (lib.cmakeBool "MULTIARC" withMultiArc)
    (lib.cmakeBool "NETROCKS" withNetRocks)
    (lib.cmakeBool "PYTHON" withPython)
  ]
  ++ lib.optionals withPython [
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Backend setup
    (lib.cmakeBool "USESDL" withSDL)
    (lib.cmakeBool "TTYX" withTTYX)
    (lib.cmakeBool "USEWX" withGUI)
  ]
  ++ lib.map (pluginSpecificCmakeBool true) plugins
  ++ lib.map (pluginSpecificCmakeBool false) (lib.subtractLists plugins supportedPlugins)
  ++ lib.optionals (builtins.elem "mtp" plugins) [
    (lib.cmakeBool "MTP_SYSTEM_LIBUSB" true)
    (lib.cmakeBool "MTP_SYSTEM_LIBMTP" true)
  ]
  ++ lib.optionals (builtins.elem "python" plugins) [
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    (lib.cmakeBool "TTYX" withTTYX)
    (lib.cmakeBool "USEWX" withGUI)
    (lib.cmakeBool "USEUCD" withUCD)
    (lib.cmakeBool "COLORER" withColorer)
    (lib.cmakeBool "MULTIARC" withMultiArc)
    (lib.cmakeBool "NETROCKS" withNetRocks)
    (lib.cmakeBool "PYTHON" withPython)
  ]
  ++ lib.optionals withPython [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    (lib.cmakeFeature "VIRTUAL_PYTHON" "python")
    (lib.cmakeFeature "VIRTUAL_PYTHON_VERSION" "python")
  ];

  runtimeDeps = [
    bash
    unzip
    zip
    xz
    gzip
    bzip2
    gnutar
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
  ]
  # Git for GitGutter plugin
  ++ lib.optional (builtins.elem "gitgutter" plugins) git
  # Tools for ADB plugin
  ++ lib.optional (builtins.elem "adb" plugins) android-tools
  ++ lib.optionals (builtins.elem "imageviewer" plugins) [
    imagemagick
    ffmpeg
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
  ];

  postInstall = ''
    wrapProgram $out/bin/far2l \
      --prefix PATH : ${lib.makeBinPath finalAttrs.runtimeDeps} \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  ''
  # Link 7z plugin if Arclite is enabled
  + lib.optionalString (builtins.elem "arclite" plugins) ''
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  ''
  # Link 7z plugin if Arclite is enabled
  + lib.optionalString (builtins.elem "arclite" plugins) ''
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Link 7z plugin
    echo "Linking 7z libraries..."
    mkdir -p $out/lib/far2l/Plugins/arclite/plug/
    for file in ${_7zz.lib}/lib/*; do
      ln -sf "$file" "$out/lib/far2l/Plugins/arclite/plug/"
    done
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch=master"
      "--version-regex=v_(.*)"
    ];
  };

  meta = {
    description = "Linux port of FAR Manager v2 with enhanced plugin support";
    homepage = "https://github.com/elfmz/far2l";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ smakarov ];
    platforms = lib.platforms.unix;
  };
})
