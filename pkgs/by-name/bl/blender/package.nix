{
  addDriverRunpath,
  alembic,
  apple-sdk_15,
  blender,
  boost,
  brotli,
  callPackage,
  ceres-solver,
  cmake,
  config,
  cudaArches ? cudaPackages.flags.realArches,
  cudaPackages,
  cudaSupport ? config.cudaSupport,
  dbus,
  draco,
  embree,
  fetchFromGitea,
  fetchFromGitHub,
  fetchpatch2,
  ffmpeg_7,
  fftw,
  fftwFloat,
  freetype,
  gettext,
  glew,
  gmp,
  intel-compute-runtime,
  intel-graphics-compiler,
  intel-llvm,
  jackaudioSupport ? false,
  jemalloc,
  jolt-physics,
  ktx-tools,
  level-zero,
  lib,
  libdecor,
  libepoxy,
  libffi,
  libGL,
  libGLU,
  libharu,
  libjack2,
  libjpeg,
  libpng,
  libsamplerate,
  libsndfile,
  libspnav,
  libtiff,
  libwebp,
  libx11,
  libxext,
  libxi,
  libxkbcommon,
  libxrender,
  libxxf86vm,
  llvmPackages,
  makeWrapper,
  manifold,
  mesa,
  meshoptimizer,
  minizip-ng,
  nix-update-script,
  oneapiSupport ? false,
  onetbb,
  openal,
  opencl-headers,
  opencolorio,
  openexr,
  openimagedenoise,
  openimageio,
  openjpeg,
  openpgl,
  opensubdiv,
  opentimelineio,
  openUsdSupport ? !stdenv.hostPlatform.isDarwin,
  openvdb,
  openxr-loader,
  pkg-config,
  potrace,
  pugixml,
  python313Packages, # must use python3Packages instead of python3.pkgs, see https://github.com/NixOS/nixpkgs/issues/211340
  rocmPackages,
  rocmSupport ? config.rocmSupport,
  rubberband,
  runCommand,
  SDL,
  shaderc,
  spaceNavSupport ? stdenv.hostPlatform.isLinux,
  sse2neon,
  stdenv,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayland-protocols,
  wayland-scanner,
  waylandSupport ? stdenv.hostPlatform.isLinux,
  weston,
  writableTmpDirAsHomeHook,
  zlib,
  zstd,
}:

let
  stdenv' = if cudaSupport then cudaPackages.backendStdenv else stdenv;

  libdecor' = libdecor.overrideAttrs (old: {
    # Blender uses private APIs, need to patch to expose them
    patches = (old.patches or [ ]) ++ [ ./libdecor.patch ];
  });

  opentimelineio' = opentimelineio.overrideAttrs (old: {
    src = old.src.override {
      rev = "31e3101e750be2aa992274ac02c0679077872e57"; # version pinned by upstream
      hash = "sha256-Rpx/PMqhmW1MNTaOLaALB/o47GNrCaWG0JbEeN2vHn8=";
    };

    patches = (old.patches or [ ]) ++ [
      (fetchpatch2 {
        url = "https://github.com/AcademySoftwareFoundation/OpenTimelineIO/commit/8ab0cf963624cfe3daf3c79c937cf603b4ef783b.patch?full_index=1";
        hash = "sha256-EpE2c2ME36ryNMtQgiWwj8uis0Qwizm6mvmN72D0DdU=";
      })
    ];

    buildInputs = old.buildInputs ++ [
      minizip-ng
      zlib
    ];

    cmakeFlags =
      old.cmakeFlags
      ++ [
        "-DOTIO_FIND_MINIZIP_NG=1"
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        # OTIO builds for both arm64 and x86_64 by default, but its dependencies
        # only provide the host architecture, so linking the other one fails.
        (lib.cmakeFeature "CMAKE_OSX_ARCHITECTURES" stdenv.hostPlatform.darwinArch)
        (lib.cmakeFeature "CMAKE_OSX_DEPLOYMENT_TARGET" stdenv.hostPlatform.darwinMinVersion)
      ];

    ${if stdenv.hostPlatform.isDarwin then "postPatch" else null} = (old.postPatch or "") + ''
      # @loader_path makes Blender look for OTIO libraries next to its executable.
      # Use the absolute store paths provided by the CMake setup hook instead.
      for subdir in opentime opentimelineio; do
        substituteInPlace "src/$subdir/CMakeLists.txt" \
          --replace-fail 'INSTALL_NAME_DIR "@loader_path"' ""
      done
    '';
  });
in

let
  stdenv = stdenv';
  libdecor = libdecor';
  opentimelineio = opentimelineio';

  embreeSupport =
    (!stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux) || stdenv.hostPlatform.isDarwin;
  openImageDenoiseSupport =
    (!stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux) || stdenv.hostPlatform.isDarwin;
  vulkanSupport = !stdenv.hostPlatform.isDarwin;

  python3Packages = python313Packages;
  python3 = python3Packages.python;
  pyPkgsOpenusd = python3Packages.openusd.override (old: {
    opensubdiv = old.opensubdiv.override { inherit cudaSupport; };
  });

  # See build_files/buildbot/config/blender_version.cmake in upstream source for version
  dlss = fetchFromGitHub {
    name = "dlss-source";
    owner = "NVIDIA";
    repo = "DLSS";
    tag = "v310.9.1";
    sparseCheckout = [ "include" ];
    hash = "sha256-dGxcmb8iLQLlIkWCr8PESeajMsn69DQZ/erOGO5h8H0=";

    meta.license = {
      shortName = "NVIDIA RTX SDKs";
      fullName = "NVIDIA RTX SDKs";
      url = "https://developer.download.nvidia.com/gameworks/NVIDIA-RTX-SDKs-License-23Jan2023.pdf";
      free = false;
      redistributable = false;
    };
  };

  # See build_files/buildbot/config/blender_version.cmake in upstream source for version
  optix = fetchFromGitHub {
    name = "optix-dev-source";
    owner = "NVIDIA";
    repo = "optix-dev";
    tag = "v8.0.0";
    hash = "sha256-SXkXZHzQH8JOkXypjjxNvT/lUlWZkCuhh6hNCHE7FkY=";

    meta.license = {
      shortName = "NVIDIA SDK EULA";
      fullName = "SOFTWARE DEVELOPER KITS, SAMPLES AND TOOLS LICENSE AGREEMENT";
      url = "https://developer.download.nvidia.com/designworks/DesignWorks_SDKs_Samples_Tools_License_distrib_use_rights_2017_06_13.pdf";
      free = false;
      redistributable = true;
    };
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "blender";
  version = "5.3.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitea {
    domain = "projects.blender.org";
    owner = "blender";
    repo = "blender";
    tag = "v${finalAttrs.version}";
    forceFetchGit = true; # tarball downloads are behind anti-bot protection
    fetchLFS = true;
    hash = "sha256-37JmUMN7UTOAbGas4btrMRYHBJJfb+dQrX+hHn1qxJE=";
  };

  patches = [
    # Blender actually wants a more recent version of eigen. However, the
    # ceres-solver dependency propagates eigen 3 and appears to be incompatible
    # with more recent versions.
    ./eigen-3-compat.patch
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    ./darwin.patch
  ];

  postPatch = ''
    substituteInPlace intern/ghost/intern/GHOST_SystemPathsUnix.cc \
      --replace-fail \
        'static const char *static_libs_path = PREFIX "/" BLENDER_INSTALL_LIBDIR;' \
        'static const char *static_libs_path = BLENDER_INSTALL_LIBDIR;'

    # GlfDrawTarget was removed in OpenUSD 26.11; the include is unused
    substituteInPlace source/blender/render/hydra/viewport_engine.cc \
      --replace-fail '#include <pxr/imaging/glf/drawTarget.h>' '#include <pxr/base/gf/vec4i.h>'
  ''
  # fmt 12.2 compat fix
  + ''
    for f in $(grep --recursive --files-with-matches --extended-regexp 'include <fmt/core\.h>' source); do
      substituteInPlace "$f" \
        --replace-fail '#include <fmt/core.h>' '#include <fmt/format.h>'
    done
    for f in $(grep --recursive --files-with-matches --extended-regexp 'include "fmt/core\.h"' source); do
      substituteInPlace "$f" \
        --replace-fail '#include "fmt/core.h"' '#include "fmt/format.h"'
    done
  ''
  + (lib.optionalString stdenv.hostPlatform.isDarwin ''
    : > build_files/cmake/platform/platform_apple_xcode.cmake
    substituteInPlace source/creator/CMakeLists.txt \
      --replace-fail '${"$"}{LIBDIR}/python' \
                '${python3}' \
      --replace-fail '${"$"}{LIBDIR}/materialx/' '${python3Packages.materialx}/'
    substituteInPlace build_files/cmake/platform/platform_apple.cmake \
      --replace-fail '${"$"}{LIBDIR}/brotli/lib/libbrotlicommon-static.a' \
                '${lib.getLib brotli}/lib/libbrotlicommon.dylib' \
      --replace-fail '${"$"}{LIBDIR}/brotli/lib/libbrotlidec-static.a' \
                '${lib.getLib brotli}/lib/libbrotlidec.dylib'
  '')
  + (lib.optionalString rocmSupport ''
    substituteInPlace extern/hipew/src/hipew.c \
      --replace-fail '"libamdhip64.so"' '"${rocmPackages.clr}/lib/libamdhip64.so"' \
      --replace-fail '"opt/rocm/hip/bin"' '"${rocmPackages.clr}/bin"'
  '')
  + (lib.optionalString oneapiSupport ''
    substituteInPlace intern/cycles/kernel/device/oneapi/CMakeLists.txt \
      --replace-fail ''\'''${cycles_kernel_runtime_lib_target_path}' '"''${CMAKE_INSTALL_LIBDIR}"'
  '');

  env.NIX_CFLAGS_COMPILE = "-I${python3}/include/${python3.libPrefix}";

  cmakeFlags = [
    "-C../build_files/cmake/config/blender_release.cmake"

    (lib.cmakeFeature "MaterialX_DIR" "${python3Packages.materialx}/lib/cmake/MaterialX")
    (lib.cmakeFeature "PYTHON_INCLUDE_DIR" "${python3}/include/${python3.libPrefix}")
    (lib.cmakeFeature "PYTHON_LIBPATH" "${python3}/lib")
    (lib.cmakeFeature "PYTHON_LIBRARY" "${python3.libPrefix}")
    (lib.cmakeFeature "PYTHON_NUMPY_INCLUDE_DIRS" "${python3Packages.numpy}/${python3.sitePackages}/numpy/_core/include")
    (lib.cmakeFeature "PYTHON_NUMPY_PATH" "${python3Packages.numpy}/${python3.sitePackages}")
    (lib.cmakeFeature "PYTHON_VERSION" "${python3.pythonVersion}")

    (lib.cmakeBool "WITH_BUILDINFO" false)
    (lib.cmakeBool "WITH_CPU_CHECK" false)
    (lib.cmakeBool "WITH_CYCLES_CUDA_BINARIES" cudaSupport)
    (lib.cmakeBool "WITH_CYCLES_DEVICE_HIP" rocmSupport)
    (lib.cmakeBool "WITH_CYCLES_DEVICE_ONEAPI" oneapiSupport)
    (lib.cmakeBool "WITH_CYCLES_ONEAPI_BINARIES" oneapiSupport)
    (lib.cmakeBool "WITH_CYCLES_DEVICE_OPTIX" cudaSupport)
    (lib.cmakeBool "WITH_CYCLES_OSL" true)
    (lib.cmakeBool "WITH_CYCLES_PARALLEL_DEVICE_KERNEL_BUILD" true)
    (lib.cmakeBool "WITH_DLSS" cudaSupport)
    (lib.cmakeBool "WITH_EMBREE" embreeSupport)
    (lib.cmakeBool "WITH_HYDRA" openUsdSupport)
    (lib.cmakeBool "WITH_INSTALL_PORTABLE" false)
    (lib.cmakeBool "WITH_JACK" jackaudioSupport)
    (lib.cmakeBool "WITH_LIBS_PRECOMPILED" false)
    (lib.cmakeBool "WITH_OPENIMAGEDENOISE" openImageDenoiseSupport)
    (lib.cmakeBool "WITH_PIPEWIRE" false)
    (lib.cmakeBool "WITH_PULSEAUDIO" false)
    (lib.cmakeBool "WITH_PYTHON_INSTALL" false)
    (lib.cmakeBool "WITH_PYTHON_INSTALL_NUMPY" false)
    (lib.cmakeBool "WITH_PYTHON_INSTALL_REQUESTS" false)
    (lib.cmakeBool "WITH_STRICT_BUILD_OPTIONS" true)
    (lib.cmakeBool "WITH_SYSTEM_GLOG" true)
    (lib.cmakeBool "WITH_USD" openUsdSupport)

    # Blender supplies its own FindAlembic.cmake (incompatible with the Alembic-supplied config file)
    (lib.cmakeFeature "ALEMBIC_INCLUDE_DIR" "${lib.getDev alembic}/include")
    (lib.cmakeFeature "ALEMBIC_LIBRARY" "${lib.getLib alembic}/lib/libAlembic${stdenv.hostPlatform.extensions.sharedLibrary}")

    # FIXME: work around cmake 4.5 weirdness
    (lib.cmakeBool "WITH_DOC_MANPAGE" false)
  ]
  ++ lib.optionals cudaSupport [
    (lib.cmakeFeature "CYCLES_CUDA_BINARIES_ARCH" (lib.concatStringsSep ";" cudaArches))
    (lib.cmakeFeature "DLSS_SDK_ROOT" "${dlss}")
    (lib.cmakeFeature "OPTIX_ROOT_DIR" "${optix}")
    (lib.cmakeBool "WITH_CYCLES_CUDA_BINARIES" true)
  ]
  ++ lib.optionals oneapiSupport [
    (lib.cmakeFeature "IGC_INSTALL_DIR" "${intel-graphics-compiler}")
    (lib.cmakeFeature "LEVEL_ZERO_ROOT_DIR" "${level-zero}")
    (lib.cmakeFeature "OCLOC_INSTALL_DIR" "${intel-compute-runtime}")
    (lib.cmakeFeature "SYCL_CPP_FLAGS" "--verbose")
    (lib.cmakeFeature "SYCL_ROOT_DIR" "${intel-llvm}")
  ]
  ++ lib.optionals rocmSupport [
    (lib.cmakeBool "WITH_CYCLES_DEVICE_HIPRT" false)
    (lib.cmakeBool "WITH_CYCLES_HIP_BINARIES" true)
  ]
  ++ lib.optionals waylandSupport [
    (lib.cmakeBool "WITH_GHOST_WAYLAND" true)
    (lib.cmakeBool "WITH_GHOST_WAYLAND_DYNLOAD" false)
  ]
  ++ lib.optionals stdenv.cc.isClang [
    (lib.cmakeFeature "PYTHON_LINKFLAGS" "") # Clang doesn't support "-export-dynamic"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "LIBDIR" "/does-not-exist")
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    (lib.cmakeFeature "SSE2NEON_INCLUDE_DIR" "${sse2neon}/include")
  ];

  preConfigure = ''
    (
      expected_python_version=$(grep -E --only-matching 'set\(_PYTHON_VERSION_SUPPORTED [0-9.]+\)' build_files/cmake/Modules/FindPythonLibsUnix.cmake | grep -E --only-matching '[0-9.]+')
      actual_python_version=$(python -c 'import sys; print(".".join(map(str, sys.version_info[0:2])))')
      if ! [[ "$actual_python_version" = "$expected_python_version" ]]; then
        echo "wrong Python version, expected '$expected_python_version', got '$actual_python_version'" >&2
        exit 1
      fi
    )
  '';

  nativeBuildInputs = [
    cmake
    makeWrapper
    pkg-config
    python3Packages.wrapPython
    python3
  ]
  ++ lib.optional oneapiSupport addDriverRunpath
  ++ lib.optionals cudaSupport [
    addDriverRunpath
    cudaPackages.cuda_nvcc
  ];

  buildInputs = [
    alembic
    boost
    ceres-solver
    draco
    ffmpeg_7
    fftw
    fftwFloat
    freetype
    gettext
    glew
    gmp
    jemalloc
    jolt-physics
    ktx-tools
    libepoxy
    libharu
    libjpeg
    libpng
    libsamplerate
    libsndfile
    libtiff
    libwebp
    manifold
    meshoptimizer
    minizip-ng
    opencolorio
    openexr
    openimageio
    openjpeg
    openpgl
    (opensubdiv.override { inherit cudaSupport; })
    opentimelineio
    onetbb
    openvdb
    openxr-loader
    potrace
    pugixml
    python3Packages.materialx
    python3Packages.openshadinglanguage
    rubberband
    zlib
    zstd
  ]
  ++ lib.optionals oneapiSupport [
    intel-compute-runtime
    intel-llvm
    opencl-headers
  ]
  ++ lib.optional (!oneapiSupport) llvmPackages.llvm
  ++ lib.optional embreeSupport embree
  ++ lib.optional rocmSupport rocmPackages.clr
  ++ lib.optional openImageDenoiseSupport (openimagedenoise.override { inherit cudaSupport; })
  ++ (
    if (!stdenv.hostPlatform.isDarwin) then
      [
        libGL
        libGLU
        libx11
        libxext
        libxi
        libxrender
        libxxf86vm
        openal
      ]
    else
      [
        SDL
        # blender chooses Metal features based on runtime system version
        # lets use the latest SDK and let Blender handle falling back on older systems.
        apple-sdk_15
        brotli
        llvmPackages.openmp
      ]
  )
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [ sse2neon ]
  ++ lib.optionals cudaSupport [ cudaPackages.cuda_cudart ]
  ++ lib.optionals openUsdSupport [ pyPkgsOpenusd ]
  ++ lib.optionals waylandSupport [
    dbus
    libdecor
    libffi
    libxkbcommon
    wayland
    wayland-protocols
    wayland-scanner
  ]
  ++ lib.optional jackaudioSupport libjack2
  ++ lib.optional spaceNavSupport libspnav
  ++ lib.optionals vulkanSupport [
    shaderc
    vulkan-headers
    vulkan-loader
  ];

  pythonPath =
    let
      ps = python3Packages;
    in
    [
      ps.cattrs
      ps.materialx
      ps.numpy
      ps.openshadinglanguage
      ps.requests
      ps.zstandard
    ]
    ++ lib.optionals openUsdSupport [ pyPkgsOpenusd ];

  blenderExecutable =
    placeholder "out"
    + (
      if stdenv.hostPlatform.isDarwin then
        "/Applications/Blender.app/Contents/MacOS/Blender"
      else
        "/bin/blender"
    );

  postInstall =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir $out/Applications
      mv $out/Blender.app $out/Applications
    ''
    + ''
      buildPythonPath "''${pythonPath[*]}"
      wrapProgram $blenderExecutable \
        --prefix PATH : $program_PATH \
        --prefix PYTHONPATH : "$program_PYTHONPATH" \
        --add-flags '--python-use-system-env'
    '';

  # Set RUNPATH so that libs in /run/opengl-driver(-32)/lib can be
  # found. See the explanation in libglvnd.
  postFixup =
    lib.optionalString (cudaSupport || oneapiSupport) ''
      for program in $out/bin/blender $out/bin/.blender-wrapped; do
        addDriverRunpath "$program"
      done
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeWrapper $out/Applications/Blender.app/Contents/MacOS/Blender $out/bin/blender
    '';

  passthru = {
    python = python3;
    pythonPackages = python3Packages;

    withPackages =
      f:
      (callPackage ./wrapper.nix { }).override {
        blender = finalAttrs.finalPackage;
        extraModules = (f python3Packages);
      };

    tests = {
      basicRender =
        runCommand "${finalAttrs.pname}-test" { nativeBuildInputs = [ mesa.llvmpipeHook ]; }
          ''
            set -euo pipefail
            cat <<'PYTHON' > scene-config.py
            import bpy
            bpy.context.scene.eevee.taa_render_samples = 32
            bpy.context.scene.cycles.samples = 32
            if ${if (stdenv.hostPlatform.isAarch64 && stdenv.hostPlatform.isLinux) then "True" else "False"}:
                bpy.context.scene.cycles.use_denoising = False
            bpy.context.scene.render.resolution_x = 100
            bpy.context.scene.render.resolution_y = 100
            bpy.context.scene.render.threads_mode = 'FIXED'
            bpy.context.scene.render.threads = 1
            PYTHON

            mkdir $out
            for engine in BLENDER_EEVEE_NEXT CYCLES; do
              echo "Rendering with $engine..."
              # Beware that argument order matters
              ${lib.getExe finalAttrs.finalPackage} \
                --background \
                -noaudio \
                --factory-startup \
                --python-exit-code 1 \
                --python scene-config.py \
                --engine "$engine" \
                --render-output "$out/$engine" \
                --render-frame 1
            done
          '';

      blenderTests = blender.overrideAttrs (old: {
        pname = "blender-tests";

        nativeBuildInputs = old.nativeBuildInputs ++ [
          python3Packages.docutils
        ];

        cmakeFlags = old.cmakeFlags ++ [
          (lib.cmakeFeature "CMAKE_INSTALL_PREFIX" "${lib.getBin blender}/bin") # Test against already-built blender
          (lib.cmakeBool "WITH_INSTALL_PORTABLE" true)
        ];

        postPatch =
          old.postPatch
          # alembic_root is the dev output, but this needs the exe
          + ''
            substituteInPlace tests/python/alembic_export_tests.py \
              --replace-fail \
                'cls.alembic_root = pathlib.Path(args.alembic_root)' \
                'cls.alembic_root = pathlib.Path("${alembic}")'
          ''
          # disable failing tests (but make them complain if they start passing)
          + ''
            cat <<'EOF' >> tests/python/CMakeLists.txt
              set_tests_properties(cycles_pointcloud_cpu PROPERTIES WILL_FAIL TRUE)
              set_tests_properties(geo_node_geometry_raycast PROPERTIES WILL_FAIL TRUE)
              set_tests_properties(geo_node_mesh_uv_unwrap PROPERTIES WILL_FAIL TRUE)
              set_tests_properties(imbuf_save PROPERTIES WILL_FAIL TRUE)
              set_tests_properties(script_bundled_modules PROPERTIES WILL_FAIL TRUE)
            EOF
          '';

        dontBuild = true;
        installPhase = ''
          runHook preInstall
          touch $out
          runHook postInstall
        '';
        postInstall = "";
        dontFixup = true;

        doInstallCheck = true;
        nativeInstallCheckInputs = [
          weston
          writableTmpDirAsHomeHook
        ];
        installCheckPhase = ''
          runHook preInstallCheck
          TBB_ENABLE_SANITIZERS=1 ctest --test-dir . --output-on-failure
          runHook postInstallCheck
        '';
      });

      tester-cudaAvailable = cudaPackages.writeGpuTestPython { } ''
        import subprocess
        subprocess.run([${
          lib.concatMapStringsSep ", " (x: ''"${x}"'') [
            (lib.getExe (blender.override { cudaSupport = true; }))
            "--background"
            "-noaudio"
            "--python-exit-code"
            "1"
            "--python"
            "${./test-cuda.py}"
          ]
        }], check=True)  # noqa: E501
      '';
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--url=https://projects.blender.org/blender/blender"
      ];
    };
  };

  meta = {
    description = "Free and open source 3D creation suite";
    homepage = "https://www.blender.org";
    license = with lib.licenses; [ gpl2Plus ];
    donationPage = "https://fund.blender.org/";

    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [
      amarshall
      veprbl
    ];
    mainProgram = "blender";
  };
})
