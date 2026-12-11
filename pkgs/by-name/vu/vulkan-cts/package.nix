{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  runCommand,
  cmake,
  ffmpeg,
  glslang,
  libdrm,
  libglvnd,
  libffi,
  libpng,
  libx11,
  libxau,
  libxdmcp,
  libxcb,
  makeWrapper,
  mesa,
  ninja,
  pkg-config,
  python3,
  spirv-headers,
  vulkan-headers,
  vulkan-loader,
  vulkan-utility-libraries,
  wayland,
  wayland-protocols,
  wayland-scanner,
  zlib,
}:
let
  renderdoc = fetchurl {
    url = "https://raw.githubusercontent.com/baldurk/renderdoc/v1.1/renderdoc/api/app/renderdoc_app.h";
    hash = "sha256-57XwqlsbDq3GOhxiTAyn9a8TOqhX1qQnGw7z0L22ho4=";
  };

  # The build system expects all these dependencies inside the external folder and
  # does not search for system-wide installations.
  # It also expects the version specified in the repository, which can be incompatible
  # with the version in nixpkgs (e.g. for SPIRV-Headers), so we don't want to patch in our packages.
  # The revisions are extracted from https://github.com/KhronosGroup/VK-GL-CTS/blob/main/external/fetch_sources.py#L290
  # with the vk-cts-sources.py script.
  sources = import ./sources.nix { inherit fetchurl fetchFromGitHub; };

  # Use pinned version from vulkan-video-samples
  shaderc-src = fetchFromGitHub {
    owner = "google";
    repo = "shaderc";
    tag = "v2024.4";
    hash = "sha256-DIpgHiYAZlCIQ/uCZ3qSucPUZ1j3tKg0VgZVun+1UnI=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vulkan-cts";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.4.7.1";
=======
<<<<<<< HEAD
  version = "1.4.7.1";
=======
  version = "1.4.7.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.7.2";
=======
  version = "1.4.7.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "VK-GL-CTS";
    rev = "vulkan-cts-${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-OXGJBHF5H8HDRdnTy6JYT1Ge7K1mRsUM0asi19WJmc8=";
=======
<<<<<<< HEAD
    hash = "sha256-OXGJBHF5H8HDRdnTy6JYT1Ge7K1mRsUM0asi19WJmc8=";
=======
    hash = "sha256-Csp0nVDU6ddOSJ1L2X0k4P6xKqgjrGdNSpI7BCNulxM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Csp0nVDU6ddOSJ1L2X0k4P6xKqgjrGdNSpI7BCNulxM=";
=======
    hash = "sha256-OXGJBHF5H8HDRdnTy6JYT1Ge7K1mRsUM0asi19WJmc8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  prePatch = ''
    mkdir -p external/renderdoc/src

    cp -r ${renderdoc} external/renderdoc/src/renderdoc_app.h

    ${sources.prePatch}

    chmod u+w -R external
  '';

  buildInputs = [
    ffmpeg
    libdrm
    libffi
    libglvnd
    libpng
    libx11
    libxau
    libxdmcp
    libxcb
    vulkan-headers
    vulkan-utility-libraries
    wayland
    wayland-protocols
    zlib
  ];

  nativeBuildInputs = [
    cmake
    makeWrapper
    ninja
    pkg-config
    python3
    wayland-scanner
  ];

  depsBuildBuild = [
    pkg-config
  ];

  cmakeFlags = [
    # Fix cts cmake not coping with absolute install dirs
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"

    "-DWAYLAND_SCANNER=wayland-scanner"
    # For vulkan-validation-layers
    "-DGLSLANG_INSTALL_DIR=${glslang}"
    "-DSPIRV_HEADERS_INSTALL_DIR=${spirv-headers}"
    "-DSELECTED_BUILD_TARGETS=deqp-vk"
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_SHADERC" "${shaderc-src}")
  ];

  postInstall = ''
    # Check that nothing was installed so far
    ! test -e $out

    mkdir -p $out/bin $out/archive-dir
    cp -a external/vulkancts/modules/vulkan/deqp-vk $out/bin/
    cp -a external/vulkancts/modules/vulkan/vulkan $out/archive-dir/
    cp -a external/vulkancts/modules/vulkan/vk-default $out/
  '';

  postFixup = ''
    patchelf --add-rpath "${vulkan-loader}/lib" --add-needed "libvulkan.so" $out/bin/deqp-vk
    wrapProgram $out/bin/deqp-vk \
      --add-flags "--deqp-archive-dir=$out/archive-dir"
  '';

  passthru.updateScript = ./update.sh;
  passthru.tests.lavapipe =
    runCommand "vulkan-cts-tests-lavapipe"
      {
        nativeBuildInputs = [
          finalAttrs.finalPackage
          mesa.llvmpipeHook
        ];
      }
      ''
        deqp-vk -n dEQP-VK.api.smoke.triangle
        touch $out
      '';

  meta = {
    description = "Khronos Vulkan Conformance Tests";
    homepage = "https://github.com/KhronosGroup/VK-GL-CTS/blob/main/external/vulkancts/README.md";
    changelog = "https://github.com/KhronosGroup/VK-GL-CTS/releases/tag/vulkan-cts-${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ Flakebi ];
  };
})
