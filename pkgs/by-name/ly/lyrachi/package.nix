{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  sqlite,
}:

let
  version = "0.5.0";
in
rustPlatform.buildRustPackage {
  pname = "lyrachi";
  inherit version;

  src = fetchFromGitHub {
    owner = "ikhsan3adi";
    repo = "lyrachi";
    tag = "v${version}";
    hash = "sha256-lSAV2kstrxY2onDTwZrmQ6cA7yeDTI58Ha6QESuu0OI=";
  };

  cargoHash = "sha256-MdQevJjH31SsKKVKwxaBuuaxOIkFQo/BznXTseUG8Do=";

  buildFeatures = [ "experimental-providers" ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    sqlite
  ];

  # These spawn the hard-coded /bin/sleep, which the build sandbox lacks.
  # The dod_6 checks are draw-performance benchmarks meant for release CI.
  checkFlags = [
    "--skip"
    "run_process_times_out_and_kills_the_child"
    "--skip"
    "run_process_honours_cancellation"
    "--skip"
    "dod_6"
  ];

  meta = {
    description = "Synchronized lyrics with animated visual stages in your terminal";
    homepage = "https://github.com/ikhsan3adi/lyrachi";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ ikhsan3adi ];
    mainProgram = "lyrachi";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
