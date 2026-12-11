{
  lib,
  fetchFromGitHub,
  libffi,
  nix-update-script,
  openssl,
  readline,
  stdenv,
  testers,
  valgrind,
  xxd,
  # Boolean flags
  checkLeaks ? false,
  enableFFI ? true,
  enableSSL ? true,
  enableThreads ? true,
  # Configurable inputs
  lineEditingLibrary ? "isocline",
}:

assert lib.elem lineEditingLibrary [
  "isocline"
  "readline"
];
stdenv.mkDerivation (finalAttrs: {
  pname = "trealla";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.15.27";
=======
<<<<<<< HEAD
  version = "3.15.27";
=======
  version = "4.1.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.1.2";
=======
  version = "3.15.27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "trealla-prolog";
    repo = "trealla-prolog";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-hzcs+nsEiW0x4Uht9BMnqQGIXRG6zq/2OP+JR0qqYpI=";
=======
<<<<<<< HEAD
    hash = "sha256-hzcs+nsEiW0x4Uht9BMnqQGIXRG6zq/2OP+JR0qqYpI=";
=======
    hash = "sha256-wa+czIR1PQysXHeH0vDhMfJ0IsmhKracXSfXySkHMiU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-wa+czIR1PQysXHeH0vDhMfJ0IsmhKracXSfXySkHMiU=";
=======
    hash = "sha256-hzcs+nsEiW0x4Uht9BMnqQGIXRG6zq/2OP+JR0qqYpI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace GNUmakefile \
      --replace-fail '-I/usr/local/include' "" \
      --replace-fail '-I/usr/local/opt/libffi/include' "" \
      --replace-fail '-L/usr/local/lib' ""
  '';

  nativeBuildInputs = [ xxd ];

  buildInputs =
    lib.optionals enableFFI [ libffi ]
    ++ lib.optionals enableSSL [ openssl ]
    ++ lib.optionals (lineEditingLibrary == "readline") [ readline ];

  nativeCheckInputs = lib.optionals finalAttrs.finalPackage.doCheck [ valgrind ];

  strictDeps = true;

  env.LC_ALL = if stdenv.hostPlatform.isDarwin then "en_US.UTF-8" else "C.UTF-8";

  makeFlags = [
    "GIT_VERSION=\"v${finalAttrs.version}\""
    "PREFIX=$(out)"
  ]
  ++ lib.optionals (lineEditingLibrary == "isocline") [ "ISOCLINE=1" ]
  ++ lib.optionals (!enableFFI) [ "NOFFI=1" ]
  ++ lib.optionals (!enableSSL) [ "NOSSL=1" ]
  ++ lib.optionals (!enableThreads) [ "NOTHREADS=1" ];

  enableParallelBuilding = true;

  postInstall = ''
    find $out/share/trealla/library -type f \
      \( -name '*.c' -o -name '*.d' -o -name '*.o' \) -delete
  '';

  doCheck = !valgrind.meta.broken;

  checkFlags = [ "test" ] ++ lib.optionals checkLeaks [ "leaks" ];

  passthru = {
    updateScript = nix-update-script { };

    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        version = "v${finalAttrs.version}";
      };
    };
  };

  meta = {
    homepage = "https://trealla-prolog.github.io/trealla/";
    description = "Compact, efficient Prolog interpreter written in ANSI C";
    longDescription = ''
      Trealla is a compact, efficient Prolog interpreter with ISO Prolog
      aspirations.
      Trealla is not WAM-based. It uses tree-walking, structure-sharing and
      deep-binding. Source is byte-code compiled to an AST that is interpreted
      at runtime. The intent and continued aim of Trealla is to be a small,
      easily ported, Prolog core.
      The name Trealla comes from the Liaden Universe books by Lee & Miller
      (where it doesn't seem to mean anything) and also a reference to the
      Trealla region of Western Australia.
    '';
    changelog = "https://github.com/trealla-prolog/trealla-prolog/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      siraben
    ];
    mainProgram = "tpl";
    platforms = lib.platforms.all;
  };
})
