{
  alsa-lib,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  glslang,
  lib,
  libglvnd,
  libx11,
  libxcursor,
  makeWrapper,
  ninja,
  stdenv,
  vulkan-headers,
  vulkan-loader,
  vulkan-validation-layers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "opengothic";
  version = "1.0.3756";

  src = fetchFromGitHub {
    owner = "Try";
    repo = "OpenGothic";
    rev = "refs/tags/v0.92";
    fetchSubmodules = true;
    hash = "sha256-6HCBmSjzV3nVDuD/7im6NtWLkDu+V+in2lUloEhp3Cc=";
  };

  patches = [
    # fix typo in cpu32 (popString returned a std::string built from a null pointer)
    (fetchpatch {
      url = "https://github.com/Try/OpenGothic/commit/c330012e8cd9568f177360f8da9bcd66ff89c5e9.patch";
      hash = "sha256-mkGynAcBGNm5wEFVGrQ+2DjAX/z9CHkiaOUyosb551s=";
    })
  ];

  nativeBuildInputs = [
    cmake
    glslang
    makeWrapper
    ninja
  ];

  buildInputs = [
    alsa-lib
    libglvnd
    libx11
    libxcursor
    vulkan-headers
    vulkan-loader
    vulkan-validation-layers
  ];

  # GCC 16 false positives turned fatal by upstream's -Werror: https://github.com/Try/OpenGothic/issues/1010
  # array-bounds in std::sort/std::vector::resize (https://gcc.gnu.org/bugzilla/show_bug.cgi?id=124945),
  # stringop-overflow in the bounds-checked string_frm::implWrite (aarch64 only)
  env.NIX_CFLAGS_COMPILE = "-Wno-error=array-bounds -Wno-error=stringop-overflow";

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/bin opengothic/Gothic2Notr

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/Gothic2Notr \
      --prefix LD_PRELOAD : "${lib.getLib alsa-lib}/lib/libasound.so.2"
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Open source re-implementation of Gothic 2: Night of the Raven";
    homepage = "https://github.com/Try/OpenGothic";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.azahi ];
    platforms = lib.platforms.linux;
    mainProgram = "Gothic2Notr";
  };
})
