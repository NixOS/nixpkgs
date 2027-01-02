{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  boost,
  curl,
  freealut,
  gd,
  libvorbis,
  libx11,
  libxml2,
  libzip,
  openal,
  SDL2,
  SDL2_image,
  versionCheckHook,
  yaml-cpp,
  zlib,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openlierox";
  version = "20260717.2";

  src = fetchFromGitHub {
    owner = "openlierox";
    repo = "openlierox";
    tag = finalAttrs.version;
    hash = "sha256-TMuw6JFChalVozKUzJ3ULCxf4ruTmArAQf1UH1HP8bw=";
  };

  postPatch = ''
    # the version comes from git or a VERSION file
    echo ${finalAttrs.version} > VERSION

    substituteInPlace src/common/StringUtils.cpp \
        --replace-fail "xmlErrorPtr" "const xmlError*"

    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 2.4)" "cmake_minimum_required(VERSION 3.10)"
    substituteInPlace CMakeOlxCommon.cmake \
      --replace-fail "cmake_minimum_required(VERSION 2.4)" "cmake_minimum_required(VERSION 3.10)"
  '';

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    SDL2
  ];

  buildInputs = [
    boost
    curl
    freealut
    gd
    libvorbis
    libx11
    libxml2
    libzip
    openal
    SDL2
    SDL2_image
    yaml-cpp
    zlib
  ];

  cmakeFlags = [
    "-DSYSTEM_DATA_DIR=${placeholder "out"}/share"
    (lib.cmakeBool "DEBUG" false)
    # extended stack traces need libbfd, libopcodes and libiberty
    (lib.cmakeBool "HASBFD" false)
    # downloads gamecontrollerdb.txt, the copy in the source is used instead
    (lib.cmakeBool "OLX_DOWNLOAD_GAMECONTROLLERDB" false)
  ];

  env.NIX_CFLAGS_COMPILE = "-I${lib.getDev libxml2}/include/libxml2";

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/* -t $out/bin

    mkdir -p $out/share/OpenLieroX
    cp -r ../share/gamedir/* $out/share/OpenLieroX

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # upstream also publishes many pre-releases
  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "Real-time game with Worms-like shooting";
    homepage = "http://openlierox.net";
    license = lib.licenses.lgpl2Plus;
    mainProgram = "openlierox";
    maintainers = with lib.maintainers; [
      iedame
      tomasajt
    ];
    platforms = lib.platforms.linux;
  };
})
