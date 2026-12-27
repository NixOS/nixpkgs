{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  git,
  pkg-config,
  python3Packages,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  xcbuild,
  zlib,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "conan";
  version = "2.36.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "conan-io";
    repo = "conan";
    tag = finalAttrs.version;
    hash = "sha256-mPtsq4kemEbno7+rk426Jm5uhS1HICB9Q6uGWbc8swg=";
  };

  pythonRelaxDeps = [
    "distro"
    "patch-ng"
    "urllib3"
  ];

  build-system = with python3Packages; [ setuptools ];

  dependencies =
    with python3Packages;
    [
      bottle
      colorama
      python-dateutil
      distro
      fasteners
      jinja2
      patch-ng
      pluginbase
      pygments
      pyjwt
      pylint # Not in `requirements.txt` but used in hooks, see https://github.com/conan-io/conan/pull/6152
      pyyaml
      requests
      tqdm
      truststore
      urllib3
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      idna
      cryptography
      pyopenssl
    ];

  nativeCheckInputs = [
    git
    pkg-config
    zlib
  ]
  ++ lib.optionals (stdenv.hostPlatform.isDarwin) [ xcbuild.xcrun ]
  ++ (with python3Packages; [
    cmake
    mock
    parameterized
    pytest-xdist
    pytestCheckHook
    webtest
  ]);

  dontUseCmakeConfigure = true;

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "conan" ];

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";
  # Without HOME, conan writes to /var/empty/.conan2 on Darwin.
  versionCheckKeepEnvironment = [ "HOME" ];

  disabledTests = [
    # Tests require network access
    "TestFTP"
    # Unstable test
    "test_shared_windows_find_libraries"
    # 'cmake' tool version 'Any' is not available
    "test_build"
    "test_conan_new"
    "test_conan_new_compiles"
    # 'clang' tool chains
    "test_detect_clang_gcc_toolchain"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Rejects paths containing nix
    "test_conditional_os"
    # Requires Apple Clang
    "test_detect_default_compilers"
    "test_detect_default_in_mac_os_using_gcc_as_default"
    # Incompatible with darwin.xattr and xcbuild from nixpkgs
    "test_dot_files"
    "test_xcrun"
    "test_xcrun_in_required_by_tool_requires"
    "test_xcrun_in_tool_requires"
    # Requires gcc to run
    "test_qbsprofile_rcflags"
    # Requires cmake executable on PATH
    "test_fix_shared_install_name_prefix"
  ];

  disabledTestPaths = [
    # Requires cmake, meson, autotools, apt-get, etc.
    "test/functional/command/runner_test.py"
    "test/functional/command/test_install_deploy.py"
    "test/functional/command/test_new.py"
    "test/functional/layout/test_editable_cmake.py"
    "test/functional/layout/test_editable_cmake_components.py"
    "test/functional/layout/test_in_subfolder.py"
    "test/functional/layout/test_source_folder.py"
    "test/functional/test_local_recipes_index.py"
    "test/functional/test_profile_detect_api.py"
    "test/functional/toolchains/"
    "test/functional/tools/scm/test_git.py"
    "test/functional/tools/system/package_manager_test.py"
    "test/functional/workspace/test_workspace.py"
    "test/functional/tools_versions_test.py"
    "test/functional/util/test_cmd_args_to_string.py"

    # Requires network access to PyPI
    "test/functional/tools/system/python_manager_test.py"

    # Test failure
    "test/unittests/tools/env/test_env_files.py"
  ];

  meta = {
    description = "Decentralized and portable C/C++ package manager";
    homepage = "https://conan.io";
    changelog = "https://github.com/conan-io/conan/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "conan";
  };
})
