{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  fetchpatch2,
  cmake,
  pkg-config,
  makeWrapper,
  bashNonInteractive,
  blas,
  lapack,
  zlib,
  mpi,
  mpiCheckPhaseHook,
  hypre,
  metis,
  parmetis,
  superlu_dist,
  mfem,
  libceed,
  petsc,
  slepc,
  nlohmann_json,
  nlohmann_json_schema_validator,
  fmt,
  scnlib,
  eigen_5,
  catch2_3,
  coreutils,
  findutils,
  gnugrep,
  which,

  withGslib ? true,
  # ParMETIS is unfree in nixpkgs, and Palace only uses it for the ParMETIS column
  # ordering of SuperLU_DIST.
  withParmetis ? false,
}:

let
  # Palace solves complex-valued problems through PETSc/SLEPc, so both must be
  # built with complex scalars. PETSc's hypre support is real-only, and Palace
  # uses hypre directly (through MFEM) rather than through PETSc, so build a
  # minimal PETSc like Palace's own superbuild does.
  petsc' = petsc.override {
    scalarType = "complex";
    withCommonDeps = false;
    fortranSupport = false;
  };
  slepc' = slepc.override {
    petsc = petsc';
    withArpack = false;
  };

  # Upstream MFEM patches Palace applies on top of MFEM 4.10, in this order (from
  # cmake/ExternalMFEM.cmake and spack_repo/local/packages/palace/package.py).
  mfemPatch =
    name: url: hash:
    fetchpatch2 {
      name = "mfem-${name}.patch";
      url = "${url}?full_index=1";
      # Upstream commits also edit MFEM's CHANGELOG, which differs from the release.
      excludes = [ "CHANGELOG" ];
      inherit hash;
    };
  mfemPatches = [
    # https://github.com/mfem/mfem/pull/3847
    (mfemPatch "pr3847"
      "https://github.com/mfem/mfem/compare/2d574015756711029556c14d096ca52c15d5b663...50ead1a9a785e3273b2a72ff59ac8ed8a496b498.diff"
      "sha256-jalubEy4ouGDcPWShU874/tCSiWX7RJ89/4s+jTuOrQ="
    )
    # https://github.com/mfem/mfem/pull/5353
    (fetchurl {
      url = "https://raw.githubusercontent.com/awslabs/palace/b22f654ab36fe01f1f3176349c60626efed1a6a2/extern/patch/mfem/mfem_pr5353.diff";
      hash = "sha256-w19YQJD5fITBL8gObVwGhRKRHRkhMuGPWqQlT1B8Xk8=";
    })
    # https://github.com/mfem/mfem/pull/5711, rebased onto the PR 5353 snapshot above
    (fetchurl {
      url = "https://raw.githubusercontent.com/awslabs/palace/3316062b3655bed6aba8e856e066c20ac213f98c/extern/patch/mfem/mfem_pr5711.diff";
      hash = "sha256-RhOgTBytiVO2QMQVrQk/QgY5C8m8Sa1dcELsO7j2tHA=";
    })
    # https://github.com/mfem/mfem/pull/5494: non-conforming mesh partitioning fixes
    (mfemPatch "pr5494"
      "https://github.com/mfem/mfem/compare/10b0b596dbc26dca384b9f25f23026b1a6403592...399d72c2b7607e25d196dc19fd70b8840eaf1cc8.diff"
      "sha256-X7ikXb4KojDxbNfyv3HPWZ9nJBkylLoO4YeRLrNyyoI="
    )
    # https://github.com/mfem/mfem/pull/5502
    (mfemPatch "pr5502"
      "https://github.com/mfem/mfem/commit/3091ba40b238c4008b67216314bb26da6738b833.diff"
      "sha256-uNI4JoaBr48s40iY0LfTC2SkepeV8PkOnG9tBvlWnpU="
    )
    # https://github.com/mfem/mfem/pull/5531
    (mfemPatch "pr5531"
      "https://github.com/mfem/mfem/commit/641e56439e63a1774f43bc2ba904797694a047ad.diff"
      "sha256-Qy1LqFOq57v4+SK0huu8OE9IGReDrp9JSvujVbnxqMc="
    )
    # https://github.com/mfem/mfem/pull/5639
    (mfemPatch "pr5639"
      "https://github.com/mfem/mfem/commit/864d476acf25135d2059d3379d208e635823f26c.diff"
      "sha256-ynQuB/qAqHpX4KIpovLTsb2DamZXtSkKA8gNwtKhDQI="
    )
    # https://github.com/mfem/mfem/pull/5698
    (mfemPatch "pr5698"
      "https://github.com/mfem/mfem/commit/e38d2e051b05ba10e27eeb96dfc556ce6424c649.diff"
      "sha256-dBKqPvFY7TyIU8+lPREzMc+8i9kQY/aPG9+XI+dgw9M="
    )
    # https://github.com/mfem/mfem/pull/5610
    (mfemPatch "pr5610"
      "https://github.com/mfem/mfem/commit/e9247694fb4e8e433df3ce24c4aaa3c5d5487c91.diff"
      "sha256-haUQ1Vq5RPNEmSil+z6Irlqm5MptJD/TR+8Aio/ZaB4="
    )
    # https://github.com/mfem/mfem/pull/5714
    (mfemPatch "pr5714"
      "https://github.com/mfem/mfem/commit/c09fb9b6c1178afaae083aa19448a9b4abc3c35f.diff"
      "sha256-bjJ35+eV+wIe22lljb4t+BSL8eqXrsBatFbdnITh9qw="
    )
    # https://github.com/mfem/mfem/pull/5717
    (mfemPatch "pr5717"
      "https://github.com/mfem/mfem/commit/d7d1f7f944d81f6f30a62a59ad70bf10f6ca1810.diff"
      "sha256-RoWVyTztoz3UL5DmMZ/EWPjeheYe8mnL967VvGcp4xk="
    )
    # https://github.com/mfem/mfem/pull/5721
    (mfemPatch "pr5721"
      "https://github.com/mfem/mfem/commit/c79f309399361b2d6aadc207087ca6dc475513b4.diff"
      "sha256-Bd1ONsi4xNNpgpx4VVAYdMDMd8bfTJvO3PHnmPPFkHo="
    )
    # https://github.com/mfem/mfem/pull/5731: SuperLUSolver supernode size setters, which
    # Palace calls
    (mfemPatch "pr5731"
      "https://github.com/mfem/mfem/commit/67dd11d697fafba16d8826172343a42e7a0c5df1.diff"
      "sha256-DVEDEXVYuAtsPVkn0RFY41D1TUAQd0db64xkh9RzDmQ="
    )
    # https://github.com/mfem/mfem/pull/5732
    (mfemPatch "pr5732"
      "https://github.com/mfem/mfem/commit/5e9a26308ef95e6a8337f7b266e9a92914adcca0.diff"
      "sha256-97kDFRrJ36AefhaylpuEtH6F41DAZESmZEDMnVsIhw0="
    )
    # https://github.com/mfem/mfem/pull/5686
    (mfemPatch "pr5686"
      "https://github.com/mfem/mfem/commit/5bee0d22ad3a88626bf577778aa7b31b28e87db0.diff"
      "sha256-XmLAApf4PSTaGpF9uCrWRF6vUtZyQ5H+nQl1WT5s29I="
    )
    # https://github.com/mfem/mfem/pull/5780
    (fetchurl {
      url = "https://raw.githubusercontent.com/awslabs/palace/48f86fa81ed110995e8bf6eda738650673077b2c/extern/patch/mfem/mfem_pr5780.diff";
      hash = "sha256-B8chRYHLXBGkmZ57xHOmehauakAMciDhstdDYA/e5vQ=";
    })
  ];

  # SuperLU_DIST patches Palace applies on top of SuperLU_DIST 9.3.1, in this order (from
  # cmake/ExternalSuperLU_DIST.cmake). Palace hosts copies of the unmerged upstream PRs.
  palacePatch =
    rev: path: hash:
    fetchurl {
      url = "https://raw.githubusercontent.com/awslabs/palace/${rev}/extern/patch/superlu_dist/${path}";
      inherit hash;
    };
  superluPatches = [
    # Column permutation with a SamePattern_SameRowPerm refactorization in single precision
    (palacePatch "517fb78665f824d9603a1efd0a5f2f494685f924" "patch_parmetis.diff"
      "sha256-E7nfwQNOeZF3/Ik4C+CPu9Fes/XozM2MyGVuStZ9bRo="
    )
    # https://github.com/xiaoyeli/superlu_dist/pull/250 through 253: lower communication
    # cost of the symbolic factorization, refactorizations and repeated solves
    (palacePatch "1fb75437c2a2ed7d75fdb8a055a84b523adfe9a7" "superlu_dist_pr250.diff"
      "sha256-2MItrtntibmC9/Et1i21UJzFpahSxvV70Qs9fzMCc6s="
    )
    (palacePatch "1fb75437c2a2ed7d75fdb8a055a84b523adfe9a7" "superlu_dist_pr251.diff"
      "sha256-+9qI+BcqBLx7vNp/X7jl5pepLTvSZoLnaTcD2uA9VPY="
    )
    (palacePatch "1fb75437c2a2ed7d75fdb8a055a84b523adfe9a7" "superlu_dist_pr252.diff"
      "sha256-e4S8635FMzqqvfOM6FwZ1YqiD+vVW/ZkxCeWaTNaR9w="
    )
    (palacePatch "1fb75437c2a2ed7d75fdb8a055a84b523adfe9a7" "superlu_dist_pr253.diff"
      "sha256-jeQgCWjPw9jC1aXmDsLADGJNxmaNUQpwndeetHXr+jQ="
    )
    # https://github.com/xiaoyeli/superlu_dist/pull/254 through 256: solves with a 3D
    # process grid, and errors instead of hangs for options it does not support
    (palacePatch "9f786de7afad77086a2a3a2bbadfe5eb324bb24b" "superlu_dist_pr254.diff"
      "sha256-blIGWn8nbj2ysbOhypGz4DExp6ZXUa2YiiPT3isSvR8="
    )
    (palacePatch "9f786de7afad77086a2a3a2bbadfe5eb324bb24b" "superlu_dist_pr255.diff"
      "sha256-aGuUC4MsVg2PtwP4WRzH85vt14ZGs3YUJlQYeXO2G/c="
    )
    (palacePatch "9f786de7afad77086a2a3a2bbadfe5eb324bb24b" "superlu_dist_pr256.diff"
      "sha256-+WWLwlC/23rdbdcIdhH2O8F3nszWBQXqlxGP5PgCwXo="
    )
  ]
  # https://github.com/xiaoyeli/superlu_dist/pull/258: without ParMETIS, keep the METIS
  # column ordering (and its use as the default) through METIS alone.
  ++ lib.optional (!withParmetis) (fetchpatch2 {
    name = "superlu_dist-pr258.patch";
    url = "https://github.com/xiaoyeli/superlu_dist/commit/a7dfeb58cccd9c8ea363e52bb5eead815f3c32f7.diff?full_index=1";
    hash = "sha256-Daiqte+vE8ilL8UnxRs5MOAQ0o2jtQONWUBTxlOSwh8=";
  });

  superlu_dist' = superlu_dist.overrideAttrs (old: {
    pname = "superlu_dist-palace";
    patches = (old.patches or [ ]) ++ superluPatches;
    buildInputs = old.buildInputs ++ lib.optional (!withParmetis) metis;
    cmakeFlags =
      old.cmakeFlags
      ++ lib.optionals (!withParmetis) [
        (lib.cmakeBool "TPL_ENABLE_METISLIB" true)
        (lib.cmakeFeature "TPL_METIS_LIBRARIES" "-lmetis")
      ];
  });

  mfem' =
    (mfem.override {
      inherit withGslib withParmetis;
      withSuperLU = true;
      superlu_dist = superlu_dist';
    }).overrideAttrs
      (old: {
        pname = "mfem-palace";
        patches = (old.patches or [ ]) ++ mfemPatches;
      });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "palace";
  # nixpkgs-update: no auto update
  # Each Palace release changes the MFEM/SuperLU_DIST patch sets in
  # extern/patch/, so mfemPatches and superluPatches above must be
  # re-synced by hand on every version bump.
  version = "0.20.0";

  src = fetchFromGitHub {
    owner = "awslabs";
    repo = "palace";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W24639gx+e5HmM58VgRV1f0X7GKLjXncfcGaAdjHUUs=";
  };

  # The top-level CMakeLists.txt is a superbuild that downloads and builds all
  # dependencies. Build the Palace project directly instead (as Spack does);
  # it still uses ../cmake, ../scripts and ../test from the source tree.
  cmakeDir = "../palace";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    makeWrapper
    mpi
  ];

  buildInputs = [
    # for patchShebangs on the `palace` launcher script
    bashNonInteractive
    blas
    lapack
    zlib
    mpi
    hypre
    metis
    mfem'
    mfem'.superlu_dist
    libceed
    petsc'
    slepc'
    nlohmann_json
    nlohmann_json_schema_validator
    fmt
    scnlib
    eigen_5
  ]
  ++ lib.optional withGslib mfem'.gslib
  ++ lib.optional withParmetis parmetis;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    # Only affects whether test/unit fetches Catch2 or uses find_package.
    (lib.cmakeBool "PALACE_BUILD_EXTERNAL_DEPS" false)
    # Printed by `palace --version`; defaults to `git describe`.
    (lib.cmakeFeature "PALACE_GIT_COMMIT_ID" finalAttrs.src.tag)
    (lib.cmakeBool "PALACE_WITH_OPENMP" false)
    (lib.cmakeBool "PALACE_WITH_CUDA" false)
    (lib.cmakeBool "PALACE_WITH_HIP" false)
    (lib.cmakeBool "PALACE_WITH_SUPERLU" true)
    (lib.cmakeBool "PALACE_WITH_STRUMPACK" false)
    (lib.cmakeBool "PALACE_WITH_MUMPS" false)
    (lib.cmakeBool "PALACE_WITH_SLEPC" true)
    (lib.cmakeBool "PALACE_WITH_ARPACK" false)
    # Requires SUNDIALS built with MPI (nvecparallel), which nixpkgs lacks.
    (lib.cmakeBool "PALACE_WITH_SUNDIALS" false)
    (lib.cmakeBool "PALACE_WITH_GSLIB" withGslib)
    (lib.cmakeBool "PALACE_WITH_PARMETIS" withParmetis)
    (lib.cmakeFeature "PETSC_DIR" "${petsc'}")
    (lib.cmakeFeature "SLEPC_DIR" "${slepc'}")
    (lib.cmakeFeature "LIBCEED_DIR" "${libceed}")
  ];

  enableParallelBuilding = true;

  postInstall = ''
    # The `palace` launcher script locates palace-<arch>.bin next to itself and
    # starts it with mpirun.
    wrapProgram $out/bin/palace \
      --prefix PATH : ${
        lib.makeBinPath [
          mpi
          coreutils
          findutils
          gnugrep
          which
        ]
      }
  '';

  # Unit tests take a long time to build; keep a quick smoke test here, and run
  # the regression cases in passthru.tests.regression.
  doInstallCheck = true;
  nativeInstallCheckInputs = [ mpiCheckPhaseHook ];
  __darwinAllowLocalNetworking = true;
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/palace --version | grep -F "${finalAttrs.src.tag}"
    $out/bin/palace --help > /dev/null

    runHook postInstallCheck
  '';

  passthru = {
    mfem = mfem';
    inherit (mfem') superlu_dist;
    petsc = petsc';
    slepc = slepc';

    # Upstream's regression cases: full solves compared against reference CSVs
    # with the tolerances in test/unit/regression/cases.cpp.
    tests.regression = finalAttrs.finalPackage.overrideAttrs (old: {
      pname = "palace-regression";
      # With Catch2 present, CMake adds the (EXCLUDE_FROM_ALL) unit-tests target,
      # whose install also copies the test data to share/palace/test/data. The
      # unit tests require MFEM built with exceptions, which upstream enables
      # only for test builds.
      buildInputs = lib.remove mfem' old.buildInputs ++ [
        (mfem'.override { withExceptions = true; })
        catch2_3
      ];
      buildFlags = [
        "all"
        "unit-tests"
      ];
      # `make install` skips the excluded test/unit directory; install it as
      # upstream's superbuild does.
      postInstall = old.postInstall + ''
        cmake --install test/unit --prefix $out
      '';
      installCheckPhase = ''
        runHook preInstallCheck

        mpirun -np 2 $out/bin/palace-unit-tests --skip-benchmarks \
          "${
            lib.concatStringsSep "," [
              "spheres"
              "cavity2d_eigenmode"
              "cavity2d_driven"
              "cavity2d_electrostatic"
              "cavity2d_magnetostatic"
              "cavity2d_transient"
            ]
          }"

        runHook postInstallCheck
      '';
    });
  };

  meta = {
    description = "3D finite element solver for computational electromagnetics";
    longDescription = ''
      Palace (PArallel LArge-scale Computational Electromagnetics) is a
      parallel finite element code for full-wave 3D electromagnetic
      simulations: eigenmode, frequency-domain driven, transient,
      electrostatic and magnetostatic analysis, used in particular for
      superconducting quantum device design.
    '';
    homepage = "https://awslabs.github.io/palace/";
    changelog = "https://github.com/awslabs/palace/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ grahamnorris ];
    mainProgram = "palace";
    platforms = lib.platforms.unix;
  };
})
