{
  fetchFromGitHub,
  fetchFromCodeberg,
  clangStdenv,
  lib,
  nixVersions,
  meson,
  cmake,
  ninja,
<<<<<<< HEAD
<<<<<<< HEAD
  boost,
=======
<<<<<<< HEAD
  boost,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  boost,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pkg-config,
  nlohmann_json,
  curl,
  openpbs,
  symlinkJoin,
  slurm,
  gitUpdater,
}:
let
  restclient-cpp = fetchFromGitHub {
    owner = "mrtazz";
    repo = "restclient-cpp";
    rev = "3356f816b161279cfbe318c45cb07c07fb8de6df";
    hash = "sha256-9//KssNRD7OJFNFdXgzsu7rKP/Nlb4wtmBjfhOt2Vgw=";
  };
  slurmJoined = symlinkJoin {
    name = "slurm";
    paths = [
      slurm
      slurm.dev
    ];
  };
  nix = nixVersions.nix_2_34;
in
clangStdenv.mkDerivation rec {
  pname = "nix-scheduler-hook";
  version = "0.11.0";

  src = fetchFromCodeberg {
    owner = "lisanna";
    repo = "nix-scheduler-hook";
    tag = "v${version}";
    hash = "sha256-IyObnqwCUqD6QqfoBRrjmxmmqikKCoEHK/VtOv8bJ5w=";
  };

  nativeBuildInputs = [
    meson
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
    boost
=======
<<<<<<< HEAD
    boost
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    boost
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    curl
    nix.libs.nix-util
    nix.libs.nix-store
    nix.libs.nix-main
    nlohmann_json
    openpbs
    slurmJoined
  ];

  postUnpack = ''
    mkdir $sourceRoot/subprojects
    cp -r ${restclient-cpp} $sourceRoot/subprojects/restclient-cpp
  '';

  # Slurm 26.11 moved the job exit code into job_exit_rc
  postPatch = ''
    substituteInPlace src/slurm-native.cc \
      --replace-fail "resp->job_array->exit_code" "resp->job_array->job_exit_rc.exit_code"
  '';

  installPhase = ''
    mkdir -p $out/bin
    mv src/nsh $out/bin
    mkdir -p $out/lib
    shopt -s extglob
    mv subprojects/restclient-cpp/librestclient_cpp.so!(*p) $out/lib
  '';

  passthru = {
    updateScript = gitUpdater {
      rev-prefix = "v";
    };
  };

  meta = {
    description = "Nix build hook that forwards builds to job schedulers";
    homepage = "https://codeberg.org/lisanna/nix-scheduler-hook";
    license = lib.licenses.lgpl21;
    mainProgram = "nsh";
    maintainers = with lib.maintainers; [ lisanna-dettwyler ];
    inherit (nix.meta) platforms;
  };
}
