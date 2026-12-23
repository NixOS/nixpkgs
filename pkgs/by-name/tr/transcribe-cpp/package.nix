{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  shaderc,
  spirv-headers,
  vulkan-headers,
  vulkan-loader,
  vulkanSupport ? stdenv.hostPlatform.isLinux,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "transcribe-cpp";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "handy-computer";
    repo = "transcribe.cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ExSBAUURQoSt5wpiyPzTqJWJgsoa3u36v8/FHhbw3nY=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
  ]
  ++ lib.optional vulkanSupport shaderc;

  buildInputs = lib.optionals vulkanSupport [
    spirv-headers
    vulkan-headers
    vulkan-loader
  ];

  # Upstream builds the CLI as an example but only installs the library.
  postPatch = ''
    echo 'install(TARGETS transcribe-cli)' >> examples/cli/CMakeLists.txt
  '';

  cmakeFlags = [
    (lib.cmakeBool "TRANSCRIBE_X86_CONSERVATIVE" true)
    (lib.cmakeBool "TRANSCRIBE_BUILD_SHARED" true)
    (lib.cmakeBool "TRANSCRIBE_VULKAN" vulkanSupport)
  ];

  doCheck = true;

  meta = {
    description = "Offline speech recognition library and command-line tool based on ggml";
    homepage = "https://github.com/handy-computer/transcribe.cpp";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.assembledev ];
    mainProgram = "transcribe-cli";
    platforms = lib.platforms.linux;
  };
})
