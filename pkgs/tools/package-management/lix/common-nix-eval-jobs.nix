{
  lib,
  suffix ? "",
  version,
  src,
  patches ? [ ],
}@args:

{
  stdenv,
  lib,
  lix,
  boost,
  capnproto,
  nlohmann_json,
  meson,
  pkg-config,
  ninja,
  cmake,
  buildPackages,
}:

stdenv.mkDerivation {
  pname = "nix-eval-jobs";
  version = "${version}${suffix}";
  inherit src patches;
  sourceRoot = "source/subprojects/nix-eval-jobs";
  buildInputs = [
    nlohmann_json
    lix
    boost
    capnproto
  ];
  nativeBuildInputs = [
    meson
    pkg-config
    ninja
    # nlohmann_json can be only discovered via cmake files
    cmake
  ]
  ++ (lib.optional stdenv.cc.isClang buildPackages.clang-tools);

  # point 'nix edit' and ofborg at the file that defines the attribute,
  # not this common file.
  pos = builtins.unsafeGetAttrPos "version" args;

  # Since this package is intimately tied to a specific Nix release, we
  # propagate the Nix used for building it to make it easier for users
  # downstream to reference it.
  passthru = {
    nix = lix;
  };

  meta = {
    description = "Hydra's builtin `hydra-eval-jobs` as a standalone tool";
    mainProgram = "nix-eval-jobs";
    homepage = "https://git.lix.systems/lix-project/lix/src/branch/main/subprojects/nix-eval-jobs";
    license = lib.licenses.gpl3;
    teams = [ lib.teams.lix ];
    platforms = lib.platforms.unix;
  };
}
