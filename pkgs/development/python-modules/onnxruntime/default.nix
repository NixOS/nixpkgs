{
  lib,
  stdenv,
  buildPythonPackage,
  python,
  onnxruntime,
  autoPatchelfHook,

  # buildInputs
  onednn,
  re2,

  # dependencies
  openvino,
  coloredlogs,
  numpy,
  packaging,
}:

# onnxruntime requires an older protobuf.
# Doing an override in protobuf in the python-packages set
# can give you a functioning Python package but note not
# all Python packages will be compatible then.
#
# Because protobuf is not always needed we remove it
# as a runtime dependency from our wheel.
#
# We do include here the non-Python protobuf so the shared libs
# link correctly. If you do also want to include the Python
# protobuf, you can add it to your Python env, but be aware
# the version likely mismatches with what is used here.

buildPythonPackage {
  inherit (onnxruntime) pname version;
  format = "wheel";
  src = onnxruntime.dist;

  unpackPhase = ''
    cp -r $src dist
    chmod +w dist
  '';

  env = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    NIX_LDFLAGS = "-z,noexecstack";
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  # This project requires fairly large dependencies such as sympy which we really don't always need.
  pythonRemoveDeps = [
    "flatbuffers"
    "protobuf"
    "sympy"
  ];

  # Libraries are not linked correctly.
  buildInputs = [
    onednn
    re2
    onnxruntime.protobuf

    # https://github.com/NixOS/nixpkgs/pull/357656 patches the onnx lib to ${pkgs.onnxruntime}/lib
    # but these files are copied into this package too. If the original non-python onnxruntime
    # package is GC-ed, cuda support in this python package will break.
    # Two options, rebuild onnxruntime twice with the different paths hard-coded, or just hold a runtime
    # dependency between the two. Option 2, because onnxruntime takes forever to build with cuda support.
    onnxruntime
  ]
  ++ lib.optionals onnxruntime.passthru.cudaSupport (
    with onnxruntime.passthru.cudaPackages;
    [
      libcublas # libcublasLt.so.XX libcublas.so.XX
      libcurand # libcurand.so.XX
      libcufft # libcufft.so.XX
      cudnn # libcudnn.soXX
      cuda_cudart # libcudart.so.XX
    ]
    ++ lib.optionals onnxruntime.passthru.ncclSupport [
      nccl # libnccl.so.XX
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ openvino ]
  );

  # dlopen'ed by libonnxruntime_providers_cuda.so since 1.31.0
  # (`runtimeDependencies` only applies to executables)
  appendRunpaths = lib.optionals onnxruntime.passthru.cudaSupport (
    map (pkg: "${lib.getLib pkg}/lib") (
      with onnxruntime.passthru.cudaPackages;
      [
        cudnn
        libcufft
      ]
    )
  );

  dependencies = [
    coloredlogs
    numpy
    packaging
  ];

  # setup.py bdist_wheel omits libonnxruntime_providers_migraphx.so unless
  # --use_migraphx is passed (which also renames the wheel to
  # onnxruntime-migraphx). Link the paired provider library from the C++
  # onnxruntime output (already in buildInputs) into onnxruntime/capi so both
  # ORT's provider loader and consumers such as immich-ml find it without
  # rebuilding the C++ package.
  postFixup = lib.optionalString onnxruntime.passthru.rocmSupport ''
    provider_lib="${onnxruntime}/lib/libonnxruntime_providers_migraphx.so"
    target="$out/${python.sitePackages}/onnxruntime/capi/libonnxruntime_providers_migraphx.so"
    test -f "$provider_lib"
    if [ ! -e "$target" ]; then
      ln -s "$provider_lib" "$target"
    fi
  '';

  # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
  # terminate called after throwing an instance of 'onnxruntime::OnnxRuntimeException'
  #
  # While this problem has existed for a while, it started occurring at import time since the update
  # of onnxruntime to 1.23.1 (https://github.com/NixOS/nixpkgs/pull/450587)
  pythonImportsCheck =
    lib.optionals (!(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64))
      [
        "onnxruntime"
      ];

  postInstallCheck =
    lib.optionalString
      (
        onnxruntime.passthru.rocmSupport && !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64)
      )
      ''
        PYTHONPATH="$out/${python.sitePackages}''${PYTHONPATH:+:$PYTHONPATH}" ${python.interpreter} -c '
        import ctypes
        from pathlib import Path
        import onnxruntime as ort

        assert "MIGraphXExecutionProvider" in ort.get_available_providers()
        provider_lib = Path(ort.__file__).parent / "capi" / "libonnxruntime_providers_migraphx.so"
        assert provider_lib.exists(), f"missing {provider_lib}"
        ctypes.CDLL(str(provider_lib))
        '
      '';

  # src is onnxruntime.dist: the top-level onnxruntime package is updated instead
  passthru.updateScript = null;

  meta = onnxruntime.meta;
}
