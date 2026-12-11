{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "samurai";
  version = "1.3";

  src = fetchFromGitHub {
    owner = "michaelforney";
    repo = "samurai";
    rev = finalAttrs.version;
    hash = "sha256-0AKbuoOG1PfH9li57X3FqGVRHlXtcmfweP5zSBks5y8=";
  };

  makeFlags = [
    "DESTDIR="
    "PREFIX=${placeholder "out"}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "LDLIBS="
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Ninja-compatible build tool written in C";
    longDescription = ''
      samurai is a ninja-compatible build tool with a focus on simplicity,
      speed, and portability.

      It is written in C99, requires various POSIX.1-2008 interfaces, and
      nowadays implements ninja build language through version 1.9.0 except for
      Microsoft (R) Visual C++ (TM) dependency handling (deps = msvc).

      It is feature-complete (but not bug-compatible) and supports most of the
      same options as ninja, using the same format for .ninja_log and
      .ninja_deps as the original ninja tool, currently version 5 and 4
      respectively.
    '';
    homepage = "https://github.com/michaelforney/samurai";
    license = with lib.licenses; [
      mit
      asl20
    ]; # see LICENSE
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ ];
    mainProgram = "samu";
    platforms = lib.platforms.all;
=======
<<<<<<< HEAD
    maintainers = [ ];
    mainProgram = "samu";
    platforms = lib.platforms.all;
=======
    maintainers = with lib.maintainers; [ evanwporter ];
    mainProgram = "samu";
    platforms = lib.platforms.unix;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = with lib.maintainers; [ evanwporter ];
    mainProgram = "samu";
    platforms = lib.platforms.unix;
=======
    maintainers = [ ];
    mainProgram = "samu";
    platforms = lib.platforms.all;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
