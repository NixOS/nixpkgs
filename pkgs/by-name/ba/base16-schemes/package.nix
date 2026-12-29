{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  pname = "base16-schemes";
  version = "0-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "tinted-theming";
    repo = "schemes";
    rev = "6f92e2d42f1ecff784a7a7b2e1dc9da00a97b8b6";
    hash = "sha256-aN2/dKjE+lLJN/2z+igmUU17+df9ayfnqeqQqQsw80E=";
  };

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/themes/
    install base16/*.yaml $out/share/themes/

    runHook postInstall
  '';

  meta = {
    description = "All the color schemes for use in base16 packages";
    homepage = "https://github.com/tinted-theming/schemes";
    maintainers = [ lib.maintainers.DamienCassou ];
    license = lib.licenses.mit;
  };
})
