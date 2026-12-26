{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  gettext,
  fcitx5,
  makeBinaryWrapper,
  qt6,
  autoPatchelfHook,
  systemdLibs,
  curl,
  libarchive,
  libpulseaudio,
  clang,
  mold,
  onnxruntime,
  sherpa-onnx,
  libopus,
  python3,
  nix-update-script,
  enableLocalAsr ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fcitx5-vinput" + lib.optionalString (!enableLocalAsr) "-lite";
  version = "3.0.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "vinput-universe";
    repo = "vinput";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GJ9M7hVcvXII43OcElI8O/XlCSXWCJSHR8qCb573EOI=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    gettext
    fcitx5
    makeBinaryWrapper
    qt6.wrapQtAppsHook
    qt6.qttools
    autoPatchelfHook
    clang
    mold
  ];

  buildInputs = [
    fcitx5
    systemdLibs
    curl
    libarchive
    libpulseaudio
    qt6.qtbase
  ]
  ++ lib.optionals enableLocalAsr [
    onnxruntime
    sherpa-onnx
  ];

  cmakeFlags = [
    # v3.0 split the frontends into self-contained packages; this attribute is
    # the Fcitx5 one, so never build the Fcitx4 or IBus frontends here.
    (lib.cmakeBool "VINPUT_BUILD_CORE" true)
    (lib.cmakeBool "VINPUT_BUILD_FCITX5_ADDON" true)
    (lib.cmakeBool "VINPUT_BUILD_FCITX4_ADDON" false)
    (lib.cmakeBool "VINPUT_BUILD_IBUS_FRONTEND" false)
    # "bundled" copies the sherpa-onnx and onnxruntime libraries that find_library() located
    # out of the store into $out/lib/fcitx5-vinput, and points the daemon's INSTALL_RPATH at
    # that directory. "system" links against the store copies instead and installs nothing.
    (lib.cmakeFeature "VINPUT_RUNTIME_MODE" "system")
    (lib.cmakeBool "VINPUT_ENABLE_LOCAL_ASR" enableLocalAsr)
    (lib.cmakeFeature "CMAKE_BUILD_TYPE" "Release")
    (lib.cmakeFeature "CMAKE_C_COMPILER" "clang")
    (lib.cmakeFeature "CMAKE_CXX_COMPILER" "clang++")
    (lib.cmakeFeature "CMAKE_LINKER" "mold")
    (lib.cmakeFeature "CMAKE_EXE_LINKER_FLAGS" "-fuse-ld=mold")
    (lib.cmakeFeature "CMAKE_SHARED_LINKER_FLAGS" "-fuse-ld=mold")
  ];

  # The command provider shells out to python3 and dlopens libopus. The Qt hook
  # leaves these binaries alone (the Qt code lives in the plugin .so), so wrap
  # them here, skipping anything it did wrap.
  postFixup = ''
    for program in $out/bin/*; do
      if head -c 2 "$program" | grep -q '#!'; then
        continue
      fi
      wrapProgram "$program" \
        --prefix PATH : ${lib.makeBinPath [ python3 ]} \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libopus ]}
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description =
      if enableLocalAsr then
        "Voice input addon for Fcitx5 with local and cloud ASR"
      else
        "Voice input addon for Fcitx5 with only cloud ASR";
    homepage = "https://github.com/vinput-universe/vinput";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ myul ];
    platforms = lib.platforms.linux;
    mainProgram = "vinput";
  };
})
