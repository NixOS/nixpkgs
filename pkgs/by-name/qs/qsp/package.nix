{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  oniguruma,
}:
stdenv.mkDerivation {
  pname = "qsp";
  version = "0-unstable-2024-11-27";
  __structuredAttrs = true;
  strictDeps = true;
  src = fetchFromGitHub {
    owner = "QSPFoundation";
    repo = "qsp";
    rev = "f6ede7f8756e49604de056fcbdfe99fa4abd4812";
    hash = "sha256-MoNam2IFnLpk02tKp+lkl4l+mBiaWNPhFc3/n4zUHcw=";
  };
  # Backport the upstream math-library check so consumers can link libqsp.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'target_link_libraries(qsp PRIVATE oniguruma::onig)' \
      'target_link_libraries(qsp PRIVATE oniguruma::onig)
    include(CheckLibraryExists)
    check_library_exists(m floor "" QSP_HAVE_LIBM)
    if(QSP_HAVE_LIBM)
      target_link_libraries(qsp PRIVATE m)
    endif()'
  '';

  buildInputs = [ oniguruma ];
  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  cmakeFlags = [
    (lib.cmakeBool "USE_INSTALLED_ONIGURUMA" true)
    # This revision calls callbacks declared with an unspecified parameter list.
    (lib.cmakeFeature "CMAKE_C_STANDARD" "17")
  ];
  meta = {
    description = "QuestSoft game engine";
    homepage = "https://qsp.org/";
    platforms = lib.platforms.unix;
    license = lib.licenses.lgpl21Plus;
    maintainers = [ lib.maintainers.JohnMolotov ];
  };
}
