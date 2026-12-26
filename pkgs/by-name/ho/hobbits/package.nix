{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libpcap,
  libusb1,
  python3,
  qt6,
  wrapGAppsHook3,
}:

let
  pocketfft = fetchFromGitHub {
    owner = "mreineck";
    repo = "pocketfft";
    rev = "4d865cba24359b05b37da4e75aee24498c3b78e7";
    hash = "sha256-CH+LtMNtL7cak9S16aU94YwBFa5LCbw4fHtL/LQhnfY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hobbits";
  version = "0.56.0";

  src = fetchFromGitHub {
    owner = "Mahlet-Inc";
    repo = "hobbits";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uRZyHBDwSD70uM/9DqQgPTGaiYGHaCM9pfW0MHu46G4=";
  };

  patches = [ ./cmake-no-fetchcontent.patch ];

  postPatch = ''
    cp --recursive --no-preserve=mode ${pocketfft} external/pocketfft
    substituteInPlace cmake/gitversion.cmake \
      --replace-fail "[Mystery Build]" "${finalAttrs.version}"
  '';

  strictDeps = true;

  buildInputs = [
    libpcap
    libusb1
    python3
    qt6.qtbase
  ];

  nativeBuildInputs = [
    cmake
    python3
    qt6.wrapQtAppsHook
    wrapGAppsHook3 # Required for org.gtk.Settings.ColorChooser
  ];

  cmakeFlags = [
    (lib.cmakeBool "HOBBITS_SUPERBUILD" false)
    (lib.cmakeBool "SELF_CONTAINED_APP" false)
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
  ];

  dontWrapGApps = true;

  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isAarch64 "-Wno-error=narrowing";

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin}
    mv $out/hobbits.app $out/Applications
    wrapProgram $out/Applications/hobbits.app/Contents/MacOS/hobbits \
      --prefix DYLD_LIBRARY_PATH : $out/Applications/hobbits.app/Contents/Frameworks
    ln -s $out/Applications/hobbits.app/Contents/MacOS/hobbits $out/bin/hobbits
    # Prevent wrapping
    find $out/Applications -type f -name "*.dylib" -exec chmod -x {} \;
  '';

  meta = {
    description = "Multi-platform GUI for bit-based analysis, processing, and visualization";
    homepage = "https://github.com/Mahlet-Inc/hobbits";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sikmir ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
