{
  lib,
  stdenv,
  buildPythonPackage,
  fetchurl,
  pythonAtLeast,

  # buildInputs
  llvmPackages,

  # build-system
  distutils,

  # dependencies
  ml-dtypes,
  absl-py,
  astunparse,
  flatbuffers,
  gast,
  google-pasta,
  grpcio,
  h5py,
  clang,
  numpy,
  opt-einsum,
  packaging,
  protobuf,
  requests,
  six,
  tensorboard,
  termcolor,
  typing-extensions,
  wrapt,

  config,
  cudaSupport ? config.cudaSupport,
  cudaPackages,
  zlib,
  python,
  addDriverRunpath,
}:

# We keep this binary build for three reasons:
# - the source build doesn't work on Darwin.
# - the source build is currently brittle and not easy to maintain
# - the source build doesn't work on NVIDIA Jetson platforms

let
  packages = import ./binary-hashes.nix;
  inherit (cudaPackages) cudatoolkit cudnn;

  isCudaJetson = cudaSupport && cudaPackages.flags.isJetsonBuild;

  # Free-threaded interpreters need cp3XXt wheels, which upstream does not provide
  pyVerNoDot =
    lib.replaceStrings [ "." ] [ "" ] python.pythonVersion
    + lib.optionalString python.isFreeThreaded "t";
  # The wheels dlopen CUDA libraries of a specific major version
  cuda = lib.optionalString cudaSupport (
    if isCudaJetson then "_jetson" else "_cuda${cudaPackages.cudaMajorVersion}"
  );
  key = "${stdenv.system}_${pyVerNoDot}${cuda}";
in
buildPythonPackage (finalAttrs: {
  pname = "tensorflow" + lib.optionalString cudaSupport "-gpu";
  version = packages."${"version" + lib.optionalString isCudaJetson "_jetson"}";
  format = "wheel";

  src = fetchurl (packages.${key} or (throw "tensorflow-bin: unsupported configuration: ${key}"));

  buildInputs = [ llvmPackages.openmp ];

  build-system = [
    distutils
  ];

  nativeBuildInputs =
    lib.optionals cudaSupport [
      addDriverRunpath
    ]
    ++ lib.optionals isCudaJetson [
      cudaPackages.autoAddCudaCompatRunpath
    ];

  pythonRemoveDeps = [
    "libclang"
    "keras"
  ]
  # google-pasta is broken on python>=3.14 and only used by the tf_upgrade_v2 migration tool
  ++ lib.optionals (pythonAtLeast "3.14") [
    "google_pasta"
  ];
  pythonRelaxDeps = [
    "h5py"
  ];
  dependencies = [
    absl-py
    astunparse
    flatbuffers
    gast
    grpcio
    h5py
    clang
    ml-dtypes
    numpy
    opt-einsum
    packaging
    protobuf
    requests
    six
    tensorboard
    termcolor
    typing-extensions
    wrapt
  ]
  ++ lib.optionals (!pythonAtLeast "3.14") [
    google-pasta
  ];

  postInstall =
    # This is a wrapper around `tensorboard.main` which collides with the actual `tensorboard` package
    ''
      rm $out/bin/tensorboard
    ''
    # Requires google-pasta, which is broken on python>=3.14
    + lib.optionalString (pythonAtLeast "3.14") ''
      rm $out/bin/tf_upgrade_v2
    '';

  preConfigure = ''
    unset SOURCE_DATE_EPOCH

    # Make sure that dist and the wheel file are writable.
    chmod u+rwx -R ./dist

    pushd dist

    for f in tensorflow-*+nv*.whl; do
      # e.g. *nv24.07* -> *nv24.7*
      mv "$f" "$(sed -E 's/(nv[0-9]+)\.0*([0-9]+)/\1.\2/' <<< "$f")"
    done

    popd
  '';

  postFixup =
    let
      distName = lib.head (lib.splitString "-" (baseNameOf finalAttrs.src.url));
    in
    # The cpu-only and CUDA 13 wheels are named `tensorflow_cpu` and `tensorflow_cuda13`.
    # Rename them to `tensorflow`, as expected by the pythonRuntimeDepsCheck of dependent packages.
    lib.optionalString (distName != "tensorflow") ''
      (
        cd $out/${python.sitePackages}

        dest="tensorflow-${finalAttrs.version}.dist-info"

        mv ${distName}-${finalAttrs.version}.dist-info "$dest"

        (
          cd "$dest"

          substituteInPlace METADATA \
            --replace-fail "${distName}" "tensorflow"
          substituteInPlace RECORD \
            --replace-fail "${distName}" "tensorflow"
        )
      )
    ''
    # Note that we need to run *after* the fixup phase because the
    # libraries are loaded at runtime. If we run in preFixup then
    # patchelf --shrink-rpath will remove the cuda libraries.
    + (
      let
        # rpaths we only need to add if CUDA is enabled.
        cudapaths = lib.optionals cudaSupport [
          cudatoolkit.out
          cudatoolkit.lib
          cudnn
        ];

        libpaths = [
          (lib.getLib stdenv.cc.cc)
          zlib
        ];

        rpath = lib.makeLibraryPath (libpaths ++ cudapaths);
      in
      lib.optionalString stdenv.hostPlatform.isLinux ''
        # This is an array containing all the directories in the tensorflow2
        # package that contain .so files.
        #
        # TODO: Create this list programmatically, and remove paths that aren't
        # actually needed.
        rrPathArr=(
          "$out/${python.sitePackages}/tensorflow.libs"
          "$out/${python.sitePackages}/tensorflow"
          "$out/${python.sitePackages}/tensorflow/compiler/mlir/lite/python"
          "$out/${python.sitePackages}/tensorflow/compiler/mlir/quantization/tensorflow/python"
          "$out/${python.sitePackages}/tensorflow/compiler/mlir/stablehlo"
          "$out/${python.sitePackages}/tensorflow/compiler/mlir/tensorflow_to_stablehlo/python"
          "$out/${python.sitePackages}/tensorflow/compiler/tf2tensorrt"
          "$out/${python.sitePackages}/tensorflow/compiler/tf2xla/ops"
          "$out/${python.sitePackages}/tensorflow/core/kernels"
          "$out/${python.sitePackages}/tensorflow/include/external/ml_dtypes"
          "$out/${python.sitePackages}/tensorflow/lite/experimental/microfrontend/python/ops"
          "$out/${python.sitePackages}/tensorflow/lite/python"
          "$out/${python.sitePackages}/tensorflow/lite/python/analyzer_wrapper"
          "$out/${python.sitePackages}/tensorflow/lite/python/interpreter_wrapper"
          "$out/${python.sitePackages}/tensorflow/lite/python/metrics"
          "$out/${python.sitePackages}/tensorflow/lite/python/optimize"
          "$out/${python.sitePackages}/tensorflow/python"
          "$out/${python.sitePackages}/tensorflow/python/autograph/impl/testing"
          "$out/${python.sitePackages}/tensorflow/python/client"
          "$out/${python.sitePackages}/tensorflow/python/data/experimental/service"
          "$out/${python.sitePackages}/tensorflow/python/framework"
          "$out/${python.sitePackages}/tensorflow/python/grappler"
          "$out/${python.sitePackages}/tensorflow/python/lib/core"
          "$out/${python.sitePackages}/tensorflow/python/lib/io"
          "$out/${python.sitePackages}/tensorflow/python/platform"
          "$out/${python.sitePackages}/tensorflow/python/profiler/internal"
          "$out/${python.sitePackages}/tensorflow/python/saved_model"
          "$out/${python.sitePackages}/tensorflow/python/tpu"
          "$out/${python.sitePackages}/tensorflow/python/util"
          "$out/${python.sitePackages}/tensorflow/tsl/python/lib/core"
          "${rpath}"
        )

        # The the bash array into a colon-separated list of RPATHs.
        rrPath=$(IFS=$':'; echo "''${rrPathArr[*]}")
        echo "about to run patchelf with the following rpath: $rrPath"

        find $out -type f \( -name '*.so' -or -name '*.so.*' \) | while read lib; do
          echo "about to patchelf $lib..."
          chmod a+rx "$lib"
          patchelf --set-rpath "$rrPath" "$lib"
          ${lib.optionalString cudaSupport ''
            addDriverRunpath "$lib"
          ''}
        done
      ''
    )
    # Symlink nvcc besides TensorFlow so that routines that require JIT can work
    # properly.
    + lib.optionalString cudaSupport ''
      ln -s ${cudaPackages.cuda_nvcc} "$out/${python.sitePackages}/tensorflow/cuda"
    '';

  pythonImportsCheck = [
    "tensorflow"
    "tensorflow.python"
    "tensorflow.python.framework"
  ];

  # postFixup renames .dist-info to `tensorflow`, which does not match `pname = "tensorflow-gpu"`
  dontCheckPythonMetadata = cudaSupport;

  meta = {
    description = "Computation using data flow graphs for scalable machine learning";
    homepage = "http://tensorflow.org";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.asl20;
    maintainers = [ ];
    # unsupported combination
    broken = stdenv.hostPlatform.isDarwin && cudaSupport || !(packages ? ${key});
  };
})
