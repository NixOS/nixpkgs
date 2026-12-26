{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  fetchpatch2,
  cmake,
  pkg-config,
  libffi,
  libx11,
  libxau,
  libxcb,
  libxdmcp,
  libxrandr,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayland-protocols,
  wayland-scanner,
  moltenvk,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vulkan-tools";
  version = "1.4.363.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "Vulkan-Tools";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-N0N4ORT1gNe3SWu28498j/UzACBxgkVujTADhegBWIs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "mock"
  ];

  patches = [
    # https://github.com/KhronosGroup/Vulkan-Tools/pull/1304
    ./wayland-scanner-find-program.patch
    # https://github.com/KhronosGroup/Vulkan-Tools/pull/1305
    ./wayland-xml-from-scanner.patch
    # https://github.com/KhronosGroup/Vulkan-Tools/pull/1299
    (fetchpatch2 {
      url = "https://github.com/KhronosGroup/Vulkan-Tools/commit/c99ac905add9979254147c0e6a668aa307459729.patch?full_index=1";
      hash = "sha256-azckbOtDXVtyNaGss49WKT1QaZUeIerVVjKMGTYdyzY=";
    })
  ];

  postPatch = ''
    substituteInPlace icd/VkICD_mock_icd.json.in \
      --replace-fail @JSON_LIBRARY_PATH@ $mock/lib/libVkICD_mock_icd${stdenv.hostPlatform.extensions.sharedLibrary}
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    vulkan-headers
    vulkan-loader
    wayland-scanner
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    libffi
    libx11
    libxau
    libxcb
    libxdmcp
    libxrandr
    wayland
    wayland-protocols
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    moltenvk
    moltenvk.dev
  ];

  # Keep the mock driver out of profiles, where the Vulkan loader would find it.
  postInstall = ''
    moveToOutput lib/libVkICD_mock_icd${stdenv.hostPlatform.extensions.sharedLibrary} $mock
    moveToOutput share/vulkan/icd.d $mock
  '';

  # The tools dlopen these libraries, so they are not on the runpath by default.
  postFixup = lib.optionalString stdenv.hostPlatform.isElf ''
    patchelf $out/bin/vulkaninfo --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]}
    patchelf $out/bin/{vkcube,vkcubepp} --add-rpath ${
      lib.makeLibraryPath [
        libx11
        libxcb
        vulkan-loader
        wayland
      ]
    }
  '';

  cmakeFlags = [
    "-DINSTALL_ICD=ON"
    # Hide dev warnings that are useless for packaging
    "-Wno-dev"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # vulkaninfo dlopens libvulkan, so it is not on the rpath by default.
    "-DCMAKE_INSTALL_RPATH=${lib.makeLibraryPath [ vulkan-loader ]}"
    "-DMOLTENVK_REPO_ROOT=${moltenvk}/share/vulkan/icd.d"
    # Don’t build the cube demo because it requires `ibtool`, which is not available in nixpkgs.
    "-DBUILD_CUBE=OFF"
  ];

  passthru.tests.mock-driver = callPackage ./test-mock-driver.nix {
    vulkan-tools = finalAttrs.finalPackage;
  };

  meta = {
    description = "Khronos official Vulkan Tools and Utilities";
    longDescription = ''
      This project provides Vulkan tools and utilities that can assist
      development by enabling developers to verify their applications correct
      use of the Vulkan API.
    '';
    homepage = "https://github.com/KhronosGroup/Vulkan-Tools";
    changelog = "https://github.com/KhronosGroup/Vulkan-Tools/releases/tag/${finalAttrs.src.tag}";
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      ralith
      ilkecan
    ];
  };
})
