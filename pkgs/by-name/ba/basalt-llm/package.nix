{
  lib,
  fetchFromGitHub,
  cudaPackages,

  # nativeBuildInputs
  cmake,
  ninja,
  autoAddDriverRunpath,
  versionCheckHook,

  # runtime
  ffmpeg-headless,
  python3,
}:

let
  inherit (cudaPackages)
    backendStdenv
    cccl
    cuda_cudart
    cuda_nvcc
    libcublas
    nvtx
    ;

  # The server's Python environment, which upstream makes with `uv sync`
  pythonEnv = python3.withPackages (
    ps: with ps; [
      jinja2
      markupsafe
      numpy
      pillow
      psutil
      pypdf
      pyyaml
      regex
      tqdm
    ]
  );
in
backendStdenv.mkDerivation (finalAttrs: {
  pname = "basalt-llm";
  version = "0.8.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "jesdga95";
    repo = "basalt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3gClVGppM6rMLjKafJuoxM9eh6tGiPnTrbMK2LQ/ulU=";
  };

  postPatch =
    # `basalt serve` refuses to start unless the Python packages match uv.lock exactly: only check their presence
    ''
      substituteInPlace serve/doctor.py \
        --replace-fail \
          'return {d["name"]: versions.get(d["name"], "") for d' \
          'return {d["name"]: "" for d'
    '';

  nativeBuildInputs = [
    autoAddDriverRunpath
    cmake
    cuda_nvcc
    ninja
  ];

  buildInputs = [
    cccl
    cuda_cudart
    libcublas
    nvtx
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" false)

    # Python environment is provided by nix instead of uv
    (lib.cmakeBool "BASALT_PYTHON_ENV" false)

    # cuBLAS and FFmpeg are dlopen'ed: their paths are added to the RUNPATH in postFixup
    (lib.cmakeBool "BASALT_CUDA_RUNPATH" false)

    # Only looked for next to nvcc otherwise
    (lib.cmakeFeature "BASALT_NVTX_INCLUDE_DIR" "${lib.getInclude nvtx}/include")
  ];

  # Binaries land in <source>/bin and there are no install rules.
  # Reproduce the layout of upstream's release archives (tools/package_release.py): the programs find their install
  # root as the directory above themselves, and run the server with <root>/.venv/bin/python.
  installPhase = ''
    runHook preInstall

    root=$out/share/basalt
    mkdir -p $root/bin $root/tools/migrations $root/data $root/.venv/bin

    pushd ..
    install -Dm755 bin/basalt bin/basalt-bench bin/basalt-vision -t $root/bin
    cp -r serve $root/
    rm -rf $root/serve/tests
    install -Dm644 tools/tokenizer.py tools/model_file.py -t $root/tools
    install -Dm644 tools/migrations/config_v1_to_v2.py -t $root/tools/migrations
    install -Dm644 pyproject.toml uv.lock -t $root
    install -Dm644 data/flags.toml -t $root/data
    cp -r data/profiles data/draft-vocab data/bench $root/data/
    popd

    ln -s ${lib.getExe pythonEnv} $root/.venv/bin/python

    mkdir -p $out/bin
    for prog in basalt basalt-bench basalt-vision; do
      ln -s $root/bin/$prog $out/bin/$prog
    done

    runHook postInstall
  '';

  # RUNPATH entries for dlopen'ed libraries must be added after patchelf --shrink-rpath
  postFixup = ''
    for prog in $out/share/basalt/bin/*; do
      patchelf --add-rpath "${
        lib.makeLibraryPath [
          libcublas
          ffmpeg-headless
        ]
      }" "$prog"
    done
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Local inference engine optimized for NVIDIA Blackwell";
    homepage = "https://github.com/jesdga95/basalt";
    changelog = "https://github.com/jesdga95/basalt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = [ lib.teams.cuda ];
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "basalt";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
