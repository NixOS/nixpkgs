{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  boost,
  bzip2,
  installShellFiles,
  llvmPackages,
  nix-update-script,
  robin-map,
  runCommand,
  xxhash,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "veryfasttree";
  version = "4.0.5";

  src = fetchFromGitHub {
    owner = "citiususc";
    repo = "veryfasttree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xoz2mK72gvNRpA4kGInAb3WHa/D8HvXprUQiJClLwh8=";
  };

  # upstream pins C++11, which robin-map 1.4 does not compile under.
  # Patch from Debian, pending upstream issue 26:
  # https://github.com/citiususc/veryfasttree/issues/26
  patches = [
    (fetchpatch {
      url = "https://salsa.debian.org/med-team/veryfasttree/-/raw/5387bf4dd252e7ff6f5ef7cc041b55e0dba3e6bb/debian/patches/robin_map.patch";
      hash = "sha256-Y5rLGhzfHITm4JltSIUsmJvdHD1tafC6m3iEjOffUQo=";
    })
  ];

  # 'register' was removed in C++17 and clang rejects it. Compilers ignore
  # the hint anyway. Three local declarations in Knuth's RNG.
  postPatch = ''
    substituteInPlace src/Knuth.cpp \
      --replace-fail "register int i,j;" "int i,j;" \
      --replace-fail "register int t,j;" "int t,j;" \
      --replace-fail "register long ss=" "long ss="
  '';

  nativeBuildInputs = [
    cmake
    installShellFiles
  ];

  # USE_SHARED links nixpkgs zlib, bzip2, robin-map, xxhash and boost headers
  # instead of the frozen copies under libs/, so security updates reach the
  # binary. CLI11 and bxzstr stay bundled: upstream has no switch for them.
  # USE_NATIVE would add -march=native, which tunes the binary to the build
  # machine and leaves it unusable elsewhere. Debian picks the same flags.
  cmakeFlags = [
    "-DUSE_SHARED=ON"
    "-DUSE_NATIVE=OFF"
  ];

  buildInputs = [
    boost
    bzip2
    robin-map
    xxhash
    zlib
  ]
  ++ lib.optional stdenv.cc.isClang llvmPackages.openmp;

  strictDeps = true;
  enableParallelBuilding = true;

  # the upstream install rule covers the binary only
  postInstall = ''
    installManPage "$cmakeDir/man/VeryFastTree.1"
  '';

  passthru = {
    updateScript = nix-update-script { };

    tests =
      let
        alignment = builtins.toFile "veryfasttree-test.fa" ''
          >seq1
          ATGAAACGTTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTACGGATCAAGTC
          >seq2
          ATGAAACGTTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTACGGATCAAGTT
          >seq3
          ATGAAACGCTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTACGGATCAAGTA
          >seq4
          ATGAAACGTTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTACGGATGAAGTG
          >seq5
          ATGAAACGTTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTACGGATCAAGAC
          >seq6
          ATGAAACGTTTCGGGCACTTAAGTCCGGTTACGAATCGGATCAGCTTAGGCCTTTTCGGATCAAGAT
        '';
      in
      {
        newick = runCommand "veryfasttree-test-newick" { } ''
          ${finalAttrs.finalPackage}/bin/VeryFastTree ${alignment} > $out
          grep -q ";" $out
        '';
      };
  };

  meta = {
    description = "Speeding up the estimation of phylogenetic trees for large alignments through parallelization and vectorization strategies";
    mainProgram = "VeryFastTree";
    homepage = "https://github.com/citiususc/veryfasttree";
    changelog = "https://github.com/citiususc/veryfasttree/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.mimame ];
    platforms = lib.platforms.unix;
  };
})
