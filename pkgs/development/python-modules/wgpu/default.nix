{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # preBuild
  wgpu-native,

  # dependencies
  cffi,
  rubicon-objc,
  sniffio,

  # optional dependency
  glfw,

  # docs
  sphinx-rtd-theme,
  sphinxHook,

  # tests
  anyio,
  imageio,
  numpy,
  psutil,
  pypng,
  pytest,
  rendercanvas,
  ruff,
  trio,

  # passthru
  testers,
  wgpu,
}:
buildPythonPackage (finalAttrs: {
  pname = "wgpu";
  version = "0.33.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pygfx";
    repo = "wgpu-py";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IP4PBv1r+oIydZUuW+Nkhka8eq+NVhk7xyECZM5FpZE=";
  };

  postPatch =
    # `requests` is only used to fetch a copy of `wgpu-native` via `tools/hatch_build.py`.
    # As we retrieve `wgpu-native` from nixpkgs instead, none of this is needed, and
    # remove an extra dependency.
    ''
      substituteInPlace pyproject.toml \
        --replace-fail \
          'requires = ["requests", "hatchling"]' \
          'requires = ["hatchling"]' \
        --replace-fail \
          '[tool.hatch.build.targets.wheel.hooks.custom]' \
          "" \
        --replace-fail \
          'path = "tools/hatch_build.py"' \
          ""
    ''
    # Skip the compute_textures example during testing, as it uses `imageio` to
    # retrieve an image of an astronaut, which touches the network.
    # Additionally skip the imgui_backend_sea and imgui_basic_example examples during testing,
    # as they depend on imgui_bundle which has not been packaged for nixpkgs.
    + ''
      substituteInPlace examples/{compute_textures.py,imgui_backend_sea.py,imgui_basic_example.py} \
        --replace-fail \
          'import wgpu' \
          'import wgpu # run_example = false'
    '';

  # wgpu-py expects to have an appropriately named wgpu-native library in wgpu/resources
  preBuild = ''
    ln -s ${wgpu-native}/lib/libwgpu_native${stdenv.hostPlatform.extensions.library} \
      wgpu/resources/libwgpu_native-release${stdenv.hostPlatform.extensions.library}
  '';

  build-system = [ hatchling ];

  pythonRemoveDeps = [
    "requests"
  ];
  dependencies =
    # Runtime dependencies
    [
      cffi
      sniffio
      # https://github.com/pygfx/wgpu-py/blob/ff8db1772f7f94bf2a3e82989f5d296d2ddbb923/pyproject.toml#L16
      (rendercanvas.overrideAttrs { doInstallCheck = false; })
    ]
    # Required only on darwin
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      rubicon-objc
    ];

  optional-dependencies = {
    # jupyter = [ jupyter_rfb ] not in nixpkgs
    glfw = [ glfw ];
    # imgui = ["imgui-bundle>=1.2.1"] not in nixpkgs

    docs = [
      sphinxHook
      sphinx-rtd-theme
    ];
  };

  pythonImportsCheck = [ "wgpu" ];

  nativeCheckInputs = [
    anyio
    imageio
    numpy
    psutil
    pypng
    pytest
    # break circular dependency cycle
    (rendercanvas.overrideAttrs { doInstallCheck = false; })
    ruff
    trio
  ];

  doCheck = true;

  installCheckPhase =
    # The remaining tests and examples require a graphics adapter, unavailable on CI builders.
    ''
      runHook preInstallCheck

      pytest \
        tests/test_api.py \
        tests/test_async.py \
        tests/test_diagnostics.py \
        tests/test_util_core.py \
        tests/test_wgpu_native_poller.py

      runHook postInstallCheck
    '';

  passthru.tests.version = testers.testVersion {
    package = wgpu;
    command = "python3 -c 'import wgpu; print(wgpu.__version__)'";
  };

  meta = {
    description = "WebGPU for Python";
    homepage = "https://github.com/pygfx/wgpu-py";
    changelog = "https://github.com/pygfx/wgpu-py/blob/${finalAttrs.src.tag}/CHANGELOG.md";

    platforms = lib.platforms.all;
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.bengsparks ];
  };
})
