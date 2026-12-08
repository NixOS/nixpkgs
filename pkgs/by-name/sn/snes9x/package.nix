{
  lib,
  SDL2,
  alsa-lib,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  gtkmm3,
  libGLX,
  libx11,
  libxdmcp,
  libxext,
  libxinerama,
  libxrandr,
  libxv,
  libepoxy,
  libpng,
  libselinux,
  minizip,
  ninja,
  pcre2,
  pkg-config,
  portaudio,
  pulseaudio,
  python3,
  stdenv,
  util-linuxMinimal,
  wrapGAppsHook3,
  zlib,
  # Boolean flags
  withGtk ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "snes9x" + lib.optionalString withGtk "-gtk";
  version = "1.63";

  src = fetchFromGitHub {
    owner = "snes9xgit";
    repo = "snes9x";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-INMVyB3alwmsApO7ToAaUWgh7jlg2MeLxqHCEnUO88U=";
  };

  patches = [
    ./glslang-include-cstdint.patch
    (fetchpatch {
      name = "CVE-2026-39199.patch";
      url = "https://github.com/snes9xgit/snes9x/commit/96b366100172723f6314c40e237b370f4f7b59f4.patch";
      hash = "sha256-oYj0vqAeChlXNnuQOAmrg7x9SU0qH18r7+1wLe981oc=";
    })
    (fetchpatch {
      name = "CVE-2026-134856.patch";
      url = "https://github.com/snes9xgit/snes9x/commit/9a7ccd07e162f724ad36fff54b3dc44b23f3fc8b.patch";
      hash = "sha256-jVcJRGE4bWLmUAf/7LP0UdypgJ6kcSxfjc4PTeYJ0nw=";
    })
  ];

  nativeBuildInputs = [
    pkg-config
    python3
  ]
  ++ lib.optionals withGtk [
    cmake
    ninja
    wrapGAppsHook3
  ];

  buildInputs = [
    libx11
    libxv
    minizip
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    pulseaudio
    libselinux
    util-linuxMinimal # provides libmount
  ]
  ++ lib.optionals (!withGtk) [
    libpng
    libxext
    libxinerama
  ]
  ++ lib.optionals withGtk [
    gtkmm3
    libepoxy
    libxdmcp
    libxrandr
    pcre2
    portaudio
    SDL2
  ];

  hardeningDisable = [ "format" ];

  configureFlags =
    lib.optionals stdenv.hostPlatform.sse4_1Support [
      "--enable-sse41"
    ]
    ++ lib.optionals stdenv.hostPlatform.avx2Support [
      "--enable-avx2"
    ];

  postPatch = lib.optionalString withGtk ''
    # Give jma SYSTEM_ZIP so it includes the system minizip headers.
    substituteInPlace gtk/CMakeLists.txt \
      --replace-fail 'target_include_directories(jma PRIVATE' 'target_compile_definitions(jma PRIVATE ''${DEFINES})
    target_include_directories(jma PRIVATE'

    # Please remove after snes9x > 1.63.  Fixed by upstream:
    # https://github.com/snes9xgit/snes9x/commit/a4b4b98fffbde417ad550480021db89f18f11a5d.patch
    substituteInPlace external/SPIRV-Cross/CMakeLists.txt \
      --replace-fail 'cmake_minimum_required(VERSION 3.0)' 'cmake_minimum_required(VERSION 3.5)'

    substituteInPlace external/glad/src/egl.c \
      --replace-fail libEGL.so.1 "${lib.getLib libGLX}/lib/libEGL.so.1"
    substituteInPlace external/glad/src/glx.c \
      --replace-fail libGL.so.1 ${lib.getLib libGLX}/lib/libGL.so.1
  '';

  preConfigure = ''
    cd ${if withGtk then "gtk" else "unix"}
  '';

  installPhase = lib.optionalString (!withGtk) ''
    runHook preInstall

    install -Dm755 snes9x -t "$out/bin/"
    install -Dm644 snes9x.conf.default -t "$out/share/doc/snes9x/"
    install -Dm644 ../docs/{control-inputs,controls,snapshots}.txt -t \
      "$out/share/doc/snes9x/"

    runHook postInstall
  '';

  enableParallelBuilding = true;

  meta =
    let
      interface = if withGtk then "GTK" else "X11";
    in
    {
      homepage = "https://www.snes9x.com";
      description = "Super Nintendo Entertainment System (SNES) emulator, ${interface} version";
      longDescription = ''
        Snes9x is a portable, freeware Super Nintendo Entertainment System (SNES)
        emulator. It basically allows you to play most games designed for the SNES
        and Super Famicom Nintendo game systems on your PC or Workstation; which
        includes some real gems that were only ever released in Japan.

        Version build with ${interface} interface.
      '';
      license = lib.licenses.unfreeRedistributable // {
        url = "https://github.com/snes9xgit/snes9x/blob/${finalAttrs.src.tag}/LICENSE";
      };
      mainProgram = "snes9x";
      maintainers = with lib.maintainers; [
        qknight
        thiagokokada
        sugar700
      ];
      platforms = lib.platforms.unix;
      broken = (withGtk && stdenv.hostPlatform.isDarwin);
    };
})
