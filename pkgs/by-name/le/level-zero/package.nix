{
  lib,
  addDriverRunpath,
  cmake,
  fetchFromGitHub,
  intel-compute-runtime,
  openvino,
  stdenv,
  testers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "level-zero";
  version = "1.34.0";

  src = fetchFromGitHub {
    owner = "oneapi-src";
    repo = "level-zero";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YX+fE+FXMQlml2H5oGOOJMy9ESM042EvRO/n0QLouWQ=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  outputs = [
    "out"
    "dev"
  ];

  patches = [
    # The loader checks for drivers in fixed directories before dlopen, ignoring RUNPATH
    ./search-run-opengl-driver.patch
  ];

  nativeBuildInputs = [
    cmake
    addDriverRunpath
  ];

  postFixup = ''
    addDriverRunpath $out/lib/libze_loader.so
    patchelf --add-rpath $out/lib $out/lib/libze_loader.so
  '';

  postInstall = ''
    substituteInPlace $out/lib/pkgconfig/*.pc --replace-fail \
      'prefix=''${pcfiledir}/../../' \
      'prefix=${placeholder "out"}'
  '';

  setupHook = ./setup-hook.sh;

  passthru = {
    tests = {
      inherit intel-compute-runtime openvino;
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage.dev;
        versionCheck = true;
      };
    };
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
  };

  meta = {
    description = "oneAPI Level Zero Specification Headers and Loader";
    homepage = "https://github.com/oneapi-src/level-zero";
    changelog = "https://github.com/oneapi-src/level-zero/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      ziguana
      recutita
    ];
    pkgConfigModules = [
      "level-zero"
      "libze_loader"
    ];
  };
})
