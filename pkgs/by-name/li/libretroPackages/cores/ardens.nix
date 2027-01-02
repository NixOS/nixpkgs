{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:
mkLibretroCore (finalAttrs: {
  core = "ardens";
  version = "0.25.16";

  src = fetchFromGitHub {
    owner = "tiberiusbrown";
    repo = "Ardens";
    tag = "v${finalAttrs.version}";
    postCheckout = ''
      git -C "$out" submodule update --init --depth 1 deps/miniz
    '';
    hash = "sha256-enVl/Bri/EiEBVTzHvkZBCW8aOHp1swYZCgxwEhwdaE=";
  };

  # Otherwise read with git
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "git_describe(ARDENS_VERSION)" "set(ARDENS_VERSION v${finalAttrs.version})"
  '';

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [ (lib.cmakeBool "ARDENS_LIBRETRO" true) ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Arduboy emulator core for libretro";
    homepage = "https://github.com/tiberiusbrown/Ardens";
    changelog = "https://github.com/tiberiusbrown/Ardens/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
  };
})
