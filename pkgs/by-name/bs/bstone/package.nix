{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  copyDesktopItems,
  desktopToDarwinBundle,
  icoutils,
  makeDesktopItem,
  makeWrapper,
  moltenvk,
  nix-update-script,
  openal,
  sdl2-compat,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bstone";
  version = "1.3.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "bibendovsky";
    repo = "bstone";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8ifvHNf+vUtoffxghMwFXpGuarMEEBF+bkSbE4M9zf0=";
  };

  # dlopen'd
  # test segfaults
  postPatch = ''
    substituteInPlace src/bstone/src/bstone_oal_audio_mixer.cpp \
      --replace-fail '"libopenal.so"' '"${lib.getLib openal}/lib/libopenal${stdenv.hostPlatform.extensions.sharedLibrary}"'
    substituteInPlace src/tests/src/tests/src/bstone_tests_memory.cpp \
      --replace-fail 'register_destroy_at();' ""
  '';

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    icoutils
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
    makeWrapper
  ];

  buildInputs = [
    openal
    sdl2-compat
  ];

  cmakeFlags = [ (lib.cmakeBool "BSTONE_TESTS" finalAttrs.finalPackage.doCheck) ];

  doCheck = true;
  # process::open_file_or_url test
  nativeCheckInputs = [ xdg-utils ];

  # The test runner links to a test library that is not installed in $out
  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export DYLD_LIBRARY_PATH="$NIX_BUILD_TOP/tests/bstone_tests"
  '';

  checkPhase = ''
    runHook preCheck
    cmake --install . --prefix "$NIX_BUILD_TOP/tests"
    pushd "$NIX_BUILD_TOP/tests/bstone_tests"
    ./bstone_tests
    popd
    runHook postCheck
  '';

  postInstall = ''
    rm -rf $out/bstone_tests
    mkdir -p $out/{bin,share/doc/bstone}
    mv $out/bstone $out/bin
    mv $out/*.txt $out/share/doc/bstone

    icotool -x $src/src/bstone/src/resources/win32/bstone_icon.ico
    for f in bstone_icon_*.png; do
      res=$(basename "$f" .png | cut -d_ -f4 | cut -dx -f1-2)
      install -Dm644 "$f" "$out/share/icons/hicolor/$res/apps/bstone.png"
    done
  ''
  # desktopToDarwinBundle needs all ten macOS icon sizes; the .ico only has
  # 16, 24, 32, 48 and 256, so make the others from the 256 one
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    for size in 16 32 128 256 512; do
      for scale in 1 2; do
        dir=''${size}x''${size}
        [[ $scale == 2 ]] && dir+=@2
        [[ -e $out/share/icons/hicolor/$dir/apps/bstone.png ]] && continue
        px=$((size * scale))
        filter=()
        if ((px > 256)); then filter=(-filter point); fi
        mkdir -p $out/share/icons/hicolor/$dir/apps
        magick $out/share/icons/hicolor/256x256/apps/bstone.png "''${filter[@]}" -resize ''${px}x''${px} \
          $out/share/icons/hicolor/$dir/apps/bstone.png
      done
    done
  '';

  # SDL does not find MoltenVK on its own, and the OpenGL shaders fail on macOS.
  # bstone sizes its picture in points, which is wrong on Retina displays;
  # drop SDL_VIDEO_HIGHDPI_DISABLED once a release has upstream's SDL3 port.
  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    wrapProgram $out/bin/bstone \
      --set-default SDL_VULKAN_LIBRARY ${moltenvk}/lib/libMoltenVK.dylib \
      --set-default SDL_VIDEO_HIGHDPI_DISABLED 1
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "bstone";
      categories = [
        "Game"
        "ActionGame"
      ];
      comment = finalAttrs.meta.description;
      desktopName = "BStone";
      exec = "bstone";
      icon = "bstone";
    })
  ];

  preVersionCheck = ''
    export SDL_VIDEODRIVER=dummy
  '';

  versionCheckKeepEnvironment = "HOME SDL_VIDEODRIVER";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Unofficial source port for the Blake Stone series";
    longDescription = ''
      BStone needs the data files of Blake Stone: Aliens of Gold or Planet
      Strike (shareware or full version). Put them in
      ~/.local/share/bibendovsky/bstone on Linux or
      ~/Library/Application Support/bibendovsky/bstone on macOS, where the
      desktop entry and BStone.app find them, or pass --data_dir.
    '';
    homepage = "https://bibendovsky.github.io/bstone";
    changelog = "https://github.com/bibendovsky/bstone/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license =
      with lib.licenses;
      AND [
        gpl2Plus
        mit
      ];
    maintainers = with lib.maintainers; [
      iedame
      keenanweaver
    ];
    platforms = lib.platforms.unix;
    mainProgram = "bstone";
  };
})
