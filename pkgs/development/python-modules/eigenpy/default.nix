{
  lib,

  buildPythonPackage,
  fetchFromGitHub,
  fontconfig,
  stdenv,

  # buildInputs
  boost,
  jrl-cmakemodules,
  suitesparse,

  # propagatedBuildInputs
  eigen,
  numpy,

  # checks
  scipy,
  testers,

  # options
  withAccelerate ? stdenv.hostPlatform.isDarwin && (lib.versionAtLeast eigen.version "3.4.90"),
  withCholmod ? false,
}:
buildPythonPackage (finalAttrs: {
  pname = "eigenpy";
  version = "3.14.0";
  pyproject = false; # Built with cmake

  src = fetchFromGitHub {
    owner = "stack-of-tasks";
    repo = "eigenpy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fYQVXCn2hElsZFQXEm313IdK/CZ+ZCmuK+Gj5uHb1c8=";
  };

  outputs = [
    "dev"
    "doc"
    "out"
  ];

  cmakeFlags = jrl-cmakemodules.docsCmakeFlags ++ [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "BUILD_TESTING_SCIPY" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "BUILD_WITH_CHOLMOD_SUPPORT" withCholmod)
    (lib.cmakeBool "BUILD_WITH_ACCELERATE_SUPPORT" withAccelerate)
  ];

  # Fontconfig error: Cannot load default config file: No such file: (null)
  env.FONTCONFIG_FILE = "${fontconfig.out}/etc/fonts/fonts.conf";

  nativeBuildInputs = jrl-cmakemodules.docsNativeBuildInputs;

  buildInputs = [
    jrl-cmakemodules
  ]
  ++ lib.optional withCholmod suitesparse;

  propagatedBuildInputs = [
    boost
    eigen
    numpy
  ];

  pythonImportsCheck = [ "eigenpy" ];

  checkInputs = [
    scipy
  ];

  passthru = {
    inherit withCholmod;
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "Bindings between Numpy and Eigen using Boost.Python";
    homepage = "https://github.com/stack-of-tasks/eigenpy";
    changelog = "https://github.com/stack-of-tasks/eigenpy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      nim65s
      wegank
    ];
    platforms = lib.platforms.unix;
    cmakeConfigModules = [ "eigenpy" ];
  };
})
