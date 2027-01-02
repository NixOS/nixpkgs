{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
}:

stdenv.mkDerivation {
  pname = "cimgui";
  version = "1.93.0";

  src = fetchFromGitHub {
    owner = "cimgui";
    repo = "cimgui";
    rev = "2a6a93fccd10f275ee9206167dc9698f6f00fac1";
    fetchSubmodules = true;
    hash = "sha256-qogtGtvQhg2Lf3sU7h5T5g9WOY+CSMZQZ5yXKGH13c8=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set_target_properties(cimgui PROPERTIES PREFIX "")' "" \
      --replace-fail 'RUNTIME DESTINATION  .' 'RUNTIME DESTINATION bin' \
      --replace-fail 'LIBRARY DESTINATION  .' 'LIBRARY DESTINATION lib' \
      --replace-fail 'ARCHIVE DESTINATION  .' 'ARCHIVE DESTINATION lib'
    # compiler wrapper introduced in nixpkgs searializes literal tabs using bash quoting, breaking clang's parser
    substituteInPlace CMakeLists.txt \
      --replace-fail 'IMGUI_IMPL_API=extern\t\"C\"\t)' '"IMGUI_IMPL_API=extern \"C\"")'
  '';

  cmakeFlags = [
    (lib.cmakeBool "CIMGUI_TEST" true)
  ];

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    ./cimgui_test

    runHook postCheck
  '';

  postInstall = ''
    install -Dm644 ../cimgui.h $dev/include/cimgui.h
    install -m644 ../imgui/*.h $dev/include/
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "C API for Dear ImGui";
    homepage = "https://github.com/cimgui/cimgui";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    platforms = lib.platforms.unix;
  };
}
