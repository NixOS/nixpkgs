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
  # The CMake project also has no install rules.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "add_library (yapi STATIC" "add_library (yapi SHARED"
    echo 'install(TARGETS yapi)' >> CMakeLists.txt
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [ libusb1 ];

  meta = {
    description = "Low-level C library used by the Yoctopuce programming libraries";
    homepage = "https://www.yoctopuce.com/EN/libraries.php";
    downloadPage = "https://github.com/yoctopuce/yoctolib_cpp";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ bohreromir ];
    platforms = lib.platforms.linux;
  };
})
