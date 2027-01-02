{
  lib,
  stdenv,
  cargo,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
  rustPlatform,
  rustc,
}:
mkLibretroCore (finalAttrs: {
  core = "boytacean";
  version = "0.16.1";

  src = fetchFromGitHub {
    owner = "joamag";
    repo = "boytacean";
    tag = finalAttrs.version;
    hash = "sha256-4zNlyzE8bidNuc/sefRobWTkFWuzAYisBDoSfjRGK0M=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-/to4SHwXJJK7LbEJa1qlrwv3InQdHicjtKfKpLz+CqM=";
  };

  extraNativeBuildInputs = [
    cargo
    rustPlatform.cargoBuildHook
    rustPlatform.cargoCheckHook
    rustPlatform.cargoSetupHook
    rustc
  ];

  buildAndTestSubdir = "frontends/libretro";
  cargoBuildType = "release";
  cargoCheckType = "release";
  doCheck = true;

  postBuild = ''
    mv target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libboytacean_libretro${stdenv.hostPlatform.extensions.sharedLibrary} \
      boytacean_libretro${stdenv.hostPlatform.extensions.sharedLibrary}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Game Boy, Game Boy Color and Game Boy Advance emulator core for libretro";
    homepage = "https://github.com/joamag/boytacean";
    changelog = "https://github.com/joamag/boytacean/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
  };
})
