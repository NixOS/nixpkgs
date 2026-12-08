{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  pkg-config,
  cmake,
  freefont_ttf,
  spice-protocol,
  nettle_4,
  libbfd,
  fontconfig,
  libffi,
  expat,
  libGL,
  nanosvg,

  libx11,
  libxkbcommon,
  libxext,
  libxrandr,
  libxi,
  libxscrnsaver,
  libxinerama,
  libxcursor,
  libxpresent,
  libxdmcp,

  wayland,
  wayland-protocols,
  wayland-scanner,

  pipewire,
  pulseaudio,
  libsamplerate,

  openGLSupport ? true,
  xorgSupport ? true,
  waylandSupport ? true,
  pipewireSupport ? true,
  pulseSupport ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "looking-glass-client";
  version = "B7";

  src = fetchFromGitHub {
    owner = "gnif";
    repo = "LookingGlass";
    rev = finalAttrs.version;
    hash = "sha256-I84oVLeS63mnR19vTalgvLvA5RzCPTXV+tSsw+ImDwQ=";
    fetchSubmodules = true;
  };

  patches = [
    ./nanosvg-unvendor.diff
    (fetchpatch {
      # nettle 4 compat
      # https://github.com/gnif/LookingGlass/pull/1271
      url = "https://github.com/gnif/PureSpice/commit/8177f993b04fd3193d3437c53fcc2fcd97bb938f.patch";
      hash = "sha256-q1jdhm4vutw5sEd2V7biHTGNq8vy1Mhoy3ZRIHTAd7M=";
      stripLen = 1;
      extraPrefix = "repos/PureSpice/";
    })
  ];

  postPatch = ''
    echo ${finalAttrs.src.rev} > VERSION
    cd client
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    libx11
    libGL
    freefont_ttf
    spice-protocol
    expat
    libbfd
    nettle_4
    fontconfig
    libffi
    nanosvg
  ]
  ++ lib.optionals xorgSupport [
    libxkbcommon
    libxi
    libxscrnsaver
    libxinerama
    libxcursor
    libxpresent
    libxext
    libxrandr
    libxdmcp
  ]
  ++ lib.optionals waylandSupport [
    libxkbcommon
    wayland
    wayland-protocols
  ]
  ++ lib.optionals pipewireSupport [
    pipewire
    libsamplerate
  ]
  ++ lib.optionals pulseSupport [
    pulseaudio
    libsamplerate
  ];

  cmakeFlags = [
    "-DOPTIMIZE_FOR_NATIVE=OFF"
  ]
  ++ lib.optionals (!openGLSupport) [ "-DENABLE_OPENGL=no" ]
  ++ lib.optionals (!xorgSupport) [ "-DENABLE_X11=no" ]
  ++ lib.optionals (!waylandSupport) [ "-DENABLE_WAYLAND=no" ]
  ++ lib.optionals (!pulseSupport) [ "-DENABLE_PULSEAUDIO=no" ]
  ++ lib.optionals (!pipewireSupport) [ "-DENABLE_PIPEWIRE=no" ];

  postInstall = ''
    mkdir -p $out/share/pixmaps
    cp $src/resources/lg-logo.png $out/share/pixmaps
  '';

  meta = {
    description = "KVM Frame Relay (KVMFR) implementation";
    longDescription = ''
      Looking Glass is an open source application that allows the use of a KVM
      (Kernel-based Virtual Machine) configured for VGA PCI Pass-through
      without an attached physical monitor, keyboard or mouse. This is the final
      step required to move away from dual booting with other operating systems
      for legacy programs that require high performance graphics.
    '';
    homepage = "https://looking-glass.io/";
    license = lib.licenses.gpl2Plus;
    mainProgram = "looking-glass-client";
    maintainers = with lib.maintainers; [
      alexbakker
      babbaj
      j-brn
    ];
    platforms = [ "x86_64-linux" ];
  };
})
