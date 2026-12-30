{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nightjar-src,
  ninja,
  vulkan-headers,
  vulkan-loader,
  vulkan-volk,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nightjar-pyrowave";
  version = "0-unstable-2026-11-11";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Themaister";
    repo = "pyrowave";
    rev = "a32b05e03d70826b19d4d11ff74fe166ed74371b";
    hash = "sha256-kUxx8fPohVoeNK3mDaowWrGgqMdD90Swr1MPge22uH8=";
  };

  # patch 0002 is omitted, it only affects the encoder
  postPatch = ''
    cp -r --no-preserve=mode ${finalAttrs.passthru.granite} Granite
    rmdir Granite/third_party/{volk,khronos/vulkan-headers}
    ln -s ${vulkan-volk.src} Granite/third_party/volk
    ln -s ${vulkan-headers.src} Granite/third_party/khronos/vulkan-headers

    for patch in $(sed -n 's/^patches=//p' ${nightjar-src}/protocol/desktop-media/pyrowave-sdk.pin | tr , '\n' | grep -v ^0002-); do
      patch -p1 < ${nightjar-src}/app/src/main/jni/pyrowave-renderer/patches/$patch.patch
    done
  '';

  nativeBuildInputs = [
    cmake
    ninja
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
  ];

  postFixup = ''
    patchelf $out/lib/libpyrowave-shared.so --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]}
  '';

  passthru.granite = fetchFromGitHub {
    owner = "Themaister";
    repo = "Granite";
    rev = "53090429539bf3404250d18fe58db971f0907c04";
    hash = "sha256-9ro0Tsf22ZQEG9CID5/7AbpZmrzZb0DyBlr/rnvvfHE=";
  };

  meta = {
    description = "Intra-only GPU video codec, with Nightjar's decoder patches";
    homepage = "https://github.com/Themaister/pyrowave";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
  };
})
