{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
  nlohmann_json,
  pkg-config,
}:
mkLibretroCore (finalAttrs: {
  core = "amiberry";
  version = "8.6.2";

  src = fetchFromGitHub {
    owner = "BlitterStudio";
    repo = "amiberry";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tLFxyFcbFya1/aHd/KkL9Rf5g2seZ1TlZ6YKm7Fo/cE=";
    fetchSubmodules = true;
  };

  # Don't embed the build date
  postPatch = ''
    substituteInPlace libretro/Makefile \
      --replace-fail '$(shell date ' '$(shell date -u -d @$(SOURCE_DATE_EPOCH) '
  '';

  extraNativeBuildInputs = [ pkg-config ];

  makefile = "Makefile";
  makeFlags = [ "NLOHMANN_JSON_INCLUDE=${nlohmann_json}/include" ];
  preBuild = "cd libretro";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Port of Amiberry to libretro";
    homepage = "https://github.com/BlitterStudio/amiberry";
    changelog = "https://github.com/BlitterStudio/amiberry/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
  };
})
