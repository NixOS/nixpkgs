{
  src,
  version,

  lib,
  rustPlatform,
  pkg-config,
  aws-lc,
}:
rustPlatform.buildRustPackage {
  pname = "nyanpasu-service";
  inherit src version;
  sourceRoot = "source/backend/nyanpasu-runtime";
  __structuredAttrs = true;

  cargoHash = "sha256-GpVY/V+Rg9eh3VLoGy1xUrpG3F7Ijh5rIudrkcRNDEU=";
  cargoBuildFlags = [
    "--package"
    "nyanpasu-service"
  ];
  env.RUSTC_BOOTSTRAP = 1;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  postPatch = ''
    # Git metadata
    sed -i '/let output = Command::new("git")/,/.collect();/c\   let command_args = ["unknown", "unknown", "1970-01-01T00:00:00Z"];' crates/nyanpasu-service-runtime/build.rs
    substituteInPlace crates/nyanpasu-service-runtime/build.rs \
      --replace-fail 'use std::{env, process::Command};' 'use std::env;' \
      --replace-fail 'command_args[2].as_str()' 'command_args[2]' \
      --replace-fail 'Utc::now().to_rfc3339_opts(SecondsFormat::Millis, true)' 'commit_date'
  '';

  doCheck = false;

  meta = {
    description = "A cross platform privileged service for Nyanpasu ";
    homepage = "https://nyanpasu.org/";
    license = lib.licenses.gpl3Plus;
    mainProgram = "nyanpasu-service";
    maintainers = with lib.maintainers; [ saltedfishes ];
    platforms = [ "x86_64-linux" ];
  };
}
