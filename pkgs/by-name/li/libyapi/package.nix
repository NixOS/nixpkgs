{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libusb1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libyapi";
  version = "2.1.16695";

  src = fetchFromGitHub {
    owner = "yoctopuce";
    repo = "yoctolib_cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W2yBEb/5Idjh+n08OCtJ4nfW8jtsR1LfvOjmnu4WiPA=";
  };

  sourceRoot = "${finalAttrs.src.name}/Sources/yapi";

  strictDeps = true;
  __structuredAttrs = true;

  # Upstream only builds a static library; the Python bindings dlopen a shared one.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "add_library (yapi STATIC" "add_library (yapi SHARED"
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [ libusb1 ];

  # The CMake project has no install rules.
  installPhase = ''
    runHook preInstall

    install -Dm755 libyapi.so.* -t $out/lib
    ln -s $(basename $out/lib/libyapi.so.*) $out/lib/libyapi.so
    install -Dm644 ../yapi.h ../ydef.h ../yversion.h -t $out/include/yapi

    runHook postInstall
  '';

  meta = {
    description = "Low-level C library used by the Yoctopuce programming libraries";
    homepage = "https://www.yoctopuce.com/EN/libraries.php";
    downloadPage = "https://github.com/yoctopuce/yoctolib_cpp";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ bohreromir ];
    platforms = lib.platforms.linux;
  };
})
