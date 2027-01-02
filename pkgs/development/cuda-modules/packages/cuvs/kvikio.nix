{
  addDriverRunpath,
  autoAddCudaCompatRunpath,
  autoAddDriverRunpath,
  backendStdenv,
  cmake,
  cuda_compat,
  cuda_cudart,
  cuda_nvcc,
  cudaNamePrefix,
  fetchFromGitHub,
  gtest,
  lib,
  libcufile,
  ninja,
  nvtx,
  rapids-cmake,
  rapids-logger,
  doCheck,
}:
let
  threadPool = fetchFromGitHub {
    owner = "bshoshany";
    repo = "thread-pool";
    rev = "097aa718f25d44315cadb80b407144ad455ee4f9";
    hash = "sha256-zhRFEmPYNFLqQCfvdAaG5VBNle9Qm8FepIIIrT9sh88=";
  };
in
backendStdenv.mkDerivation (finalAttrs: {
  name = "${cudaNamePrefix}-${finalAttrs.pname}-${finalAttrs.version}";
  pname = "kvikio";
  version = "26.10.00";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "rapidsai";
    repo = "kvikio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4IYNm1l9mp5KUZNSAM2Z3z7eY2fXdn79pK+9Doq6bK0=";
  };

  sourceRoot = "${finalAttrs.src.name}/cpp";

  nativeBuildInputs = [
    autoAddDriverRunpath
    cmake
    cuda_nvcc
    ninja
    rapids-cmake
  ]
  ++ lib.optional autoAddCudaCompatRunpath.enableHook autoAddCudaCompatRunpath;

  propagatedBuildInputs = [
    cuda_cudart
    libcufile
    nvtx
    rapids-logger
  ];

  cmakeFlags = [
    (lib.cmakeBool "KvikIO_BUILD_EXAMPLES" false)
    (lib.cmakeBool "KvikIO_BUILD_NSYS_PLUGIN" false)
    (lib.cmakeBool "KvikIO_REMOTE_SUPPORT" false)
    (lib.cmakeBool "KvikIO_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeFeature "CPM_GTest_SOURCE" gtest.src.outPath)
    (lib.cmakeFeature "CPM_bs_thread_pool_SOURCE" threadPool.outPath)
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
  ];

  inherit doCheck;
  requiredSystemFeatures = lib.optional doCheck "cuda";

  preCheck = lib.optionalString finalAttrs.finalPackage.doCheck ''
    export LD_LIBRARY_PATH="${lib.optionalString autoAddCudaCompatRunpath.enableHook "${cuda_compat}/compat:"}${addDriverRunpath.driverLink}/lib:${lib.getLib libcufile}/lib"
  '';

  postFixup = ''
    patchelf --add-rpath "${lib.getLib libcufile}/lib" "$out/lib/libkvikio.so"
  '';

  meta = {
    description = "High Performance File IO";
    homepage = "https://github.com/rapidsai/kvikio";
    changelog = "https://github.com/rapidsai/kvikio/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    teams = [ lib.teams.cuda ];
  };
})
