{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  installFonts,
  nix-update-script,
  openmono-nerd,
  openmono-kinky,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono";
  version = "1.001";

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMono-${finalAttrs.version}.zip";
    hash = "sha256-lDK1CMseeoOSYmFuaWfFjNr88Y0e9tukbRGsNpVjdHc=";
  };

  nativeBuildInputs = [
    unzip
    installFonts
  ];

  postInstall = ''
    install -Dm644 OFL.txt "$out/share/doc/${finalAttrs.pname}/OFL.txt"
  '';

  passthru = {
    inherit openmono-nerd openmono-kinky;

    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex=^v([0-9.]+)$"
        "--subpackage"
        "openmono-nerd"
        "--subpackage"
        "openmono-kinky"
      ];
    };
  };

  meta = {
    description = "Monospace font family for code and terminals with ligatures, nine weights and five widths";
    homepage = "https://github.com/anomalyco/openmono";
    changelog = "https://github.com/anomalyco/openmono/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.r1w1s1 ];
    platforms = lib.platforms.all;
  };
})
