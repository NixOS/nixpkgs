{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  addDriverRunpath,
  bashNonInteractive,
  cmake,
  pkgConfigCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libvpl";
  version = "2.18.0";

  src = fetchFromGitHub {
    owner = "intel";
    repo = "libvpl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0e8kwiq+Sc9RZBJ+D1eVm7X9v8k46EuCiyjPvEa2dfQ=";
  };

  patches = [
    (replaceVars ./opengl-driver-lib.patch {
      inherit (addDriverRunpath) driverLink;
    })
  ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ cmake ];
  buildInputs = [ bashNonInteractive ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    # vars.sh prepends the installation prefix to these paths.
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
  ];

  # The dispatcher tests load shared libraries as mock runtimes.
  doCheck = !stdenv.hostPlatform.isStatic;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ pkgConfigCheckHook ];
  pkgConfigModules = [ "vpl" ];
  # vpl.pc reports the API version without the patch number.
  dontPkgConfigCheckVersion = true;

  meta = {
    description = "Intel Video Processing Library";
    homepage = "https://intel.github.io/libvpl/";
    changelog = "https://github.com/intel/libvpl/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = lib.platforms.linux;
    inherit (finalAttrs) pkgConfigModules;
  };
})
