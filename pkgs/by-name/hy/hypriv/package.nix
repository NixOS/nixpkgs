{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  exiv2,
  hyprtoolkit,
  hyprutils,
  libdrm,
  pixman,
  libxkbcommon,
  gtest,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hypriv";
  version = "0.1.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hypriv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NDQ74egJeOFm6TRMbR7Ca5Pk1XLmxKB6hY/LgpzDuDA=";
  };

  # Allow running tests in Release builds.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "set(BUILD_TESTING OFF)" ""
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    exiv2
    hyprtoolkit
    hyprutils
    libdrm
    pixman
    libxkbcommon
  ];

  checkInputs = [ gtest ];

  doCheck = true;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.doCheck)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "An image viewer written in hyprtoolkit";
    homepage = "https://github.com/hyprwm/hypriv";
    changelog = "https://github.com/hyprwm/hypriv/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ r1w1s1 ];
    teams = [ lib.teams.hyprland ];
    mainProgram = "hypriv";
    platforms = lib.platforms.linux;
  };
})
