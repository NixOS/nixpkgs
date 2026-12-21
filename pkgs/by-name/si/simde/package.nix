{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "simde";
  version = "0.8.4";

  src = fetchFromGitHub {
    owner = "simd-everywhere";
    repo = "simde";
    rev = "v${finalAttrs.version}";
    hash = "sha256-s6RWDdjCn0d4sBkWgEw3eX07O9JTOCIIF9XSz38ezXw=";
  };

  nativeBuildInputs = [
    meson
    ninja
  ];

  meta = {
    homepage = "https://simd-everywhere.github.io";
    description = "Implementations of SIMD instruction sets for systems which don't natively support them";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ whiteley ];
    platforms = lib.flatten (
      with lib.platforms;
      [
        arm
        armv7
        aarch64
        x86
        power
        mips
        riscv
      ]
    );
  };
})
