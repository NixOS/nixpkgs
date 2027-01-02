{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  eigen,
  nlopt,
  ipopt,
  boost,
  onetbb,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pagmo2";
  version = "2.19.1";

  src = fetchFromGitHub {
    owner = "esa";
    repo = "pagmo2";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ido3e0hQLDEPT0AmsfAVTPlGbWe5QBkxgRO6Fg1wp/c=";
  };

  patches = [
    # C++20 changes whether stateless lambdas are default-constructible,
    # breaking the `bfe` test. As C++20 becomes the default in GCC 16, this
    # causes pagmo2 to fail to build. We vendor a patch from an open PR to fix
    # the test to match the new behavior of C++20.
    # Issue: https://github.com/esa/pagmo2/issues/632
    # PR: https://github.com/esa/pagmo2/pull/634
    ./cxx20-bfe-test.patch
  ];

  outputs = [
    "out"
    "dev"
  ];

  # The installed CMake package hardcodes $out as its import prefix, so the
  # headers must be installed to (and exported from) $dev directly rather
  # than moved there after install.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail '$<INSTALL_INTERFACE:include>' '$<INSTALL_INTERFACE:''${CMAKE_INSTALL_INCLUDEDIR}>' \
      --replace-fail 'DESTINATION include)' 'DESTINATION ''${CMAKE_INSTALL_INCLUDEDIR})' \
      --replace-fail 'DESTINATION include/pagmo)' 'DESTINATION ''${CMAKE_INSTALL_INCLUDEDIR}/pagmo)'
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    onetbb
  ];

  propagatedBuildInputs = [
    eigen
    nlopt
    ipopt
    boost
  ];

  cmakeFlags = [
    (lib.cmakeBool "PAGMO_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "PAGMO_WITH_EIGEN3" true)
    (lib.cmakeBool "PAGMO_WITH_NLOPT" true)
    (lib.cmakeBool "PAGMO_WITH_IPOPT" true)
  ];

  env = {
    # Workaround clang17+ / lto bug
    # See https://github.com/esa/pagmo2/pull/585
    # Should be removed in new release
    NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-fno-assume-unique-vtables";
  };

  doCheck = true;

  passthru = {
    tests.cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://esa.github.io/pagmo2/";
    description = "Scientific library for massively parallel optimization";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.costrouc ];
    cmakeConfigModules = [ "pagmo" ];
  };
})
