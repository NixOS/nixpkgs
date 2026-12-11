{
  lib,
  stdenv,
  boost,
  cmake,
  fetchFromGitHub,
  ninja,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nihstro";
  version = "0-unstable-2026-03-18";

  src = fetchFromGitHub {
    owner = "neobrain";
    repo = "nihstro";
    rev = "a969b1a6849b02679a1858847ba18bedd3a19d44";
    hash = "sha256-y593WuWXlc3lCZdxOYLscxHlW/wf7Z2yIpaKHLy40Ac=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [ boost ];

  # shader_bytecode.h specializes std::make_unsigned, which clang rejects by default.
  # azahar builds nihstro's headers with the same flag.
<<<<<<< HEAD
<<<<<<< HEAD
  NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";
=======
<<<<<<< HEAD
  NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";
=======
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";
=======
  NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-invalid-specialization";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru = {
    updateScript = unstableGitUpdater {
      hardcodeZeroVersion = true;
    };
  };

  meta = {
    description = "3DS shader assembler and disassembler";
    homepage = "https://github.com/neobrain/nihstro";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ getchoo ];
    mainProgram = "nihstro-assemble";
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };
})
