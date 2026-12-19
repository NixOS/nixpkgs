{
  lib,
  stdenv,
  fetchFromGitHub,
  sdl3,
  libGL,
  cmake,
  makeWrapper,
  unstableGitUpdater,
  xcbuild,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bugdom";
  version = "1.3.4-unstable-2025-03-08";

  src = fetchFromGitHub {
    owner = "jorio";
    repo = "bugdom";
    rev = "7d7ad9979a86a7a149a85611bb01b06a339f4805";
    hash = "sha256-DGOKb2k4j6fuykQnLdys4knPf1hWxp3Q1yqS8jFoX3c=";
    fetchSubmodules = true;
  };

  # CMake generates Info.plist read-only, plutil rewrites it in place
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'COMMAND plutil' 'COMMAND chmod u+w ''${INFO_PLIST} COMMAND plutil'
  '';

  buildInputs = [

    sdl3
    libGL
  ];

  nativeBuildInputs = [
    cmake
    makeWrapper
  ]
  # for plutil, which sets Info.plist keys after linking
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ xcbuild ];

  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-DCMAKE_OSX_ARCHITECTURES=${stdenv.hostPlatform.darwinArch}"
  ];

  # The game data has nothing to strip, and strip segfaults on some of its textures
  ${if stdenv.hostPlatform.isDarwin then "stripExclude" else null} = [
    "Applications/Bugdom.app/Contents/Resources/*"
  ];

  installPhase = ''
    runHook preInstall

  ''
  + (
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/{bin,Applications}
        mv {,$out/Applications/}Bugdom.app
        makeWrapper $out/{Applications/Bugdom.app/Contents/MacOS,bin}/Bugdom
      ''
    else
      ''
        mkdir -p $out/share/bugdom
        mv Data $out/share/bugdom
        install -Dm755 {.,$out/bin}/Bugdom
        wrapProgram $out/bin/Bugdom --run "cd $out/share/bugdom"
        install -Dm644 $src/packaging/io.jor.bugdom.desktop $out/share/applications/io.jor.bugdom.desktop
        install -Dm644 $src/packaging/io.jor.bugdom.png -t $out/share/icons/hicolor/512x512/apps
        install -Dm644 $src/packaging/io.jor.bugdom.appdata.xml -t $out/share/metainfo
      ''
  )
  + ''

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Port of Bugdom, a 1999 Macintosh game by Pangea Software, for modern operating systems";
    homepage = "https://github.com/jorio/Bugdom";
    license = lib.licenses.cc-by-sa-40;
    maintainers = with lib.maintainers; [
      iedame
      lux
    ];
    mainProgram = "Bugdom";
    platforms = lib.platforms.unix;
  };
})
