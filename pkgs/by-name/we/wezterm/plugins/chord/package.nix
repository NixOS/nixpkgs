{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "chord";
  version = "1.3.2";

  src = fetchFromGitHub {
    owner = "sravioli";
    repo = "chord.wz";
    tag = "${finalAttrs.version}";
    hash = "sha256-XMK2KbiaPwBC2L+jEKxZkUGYewfxmRW+C9rR9w7YPZw=";
  };

  installPhase = ''
    runHook preInstall
    cp -R . $out
    runHook postInstall
  '';

  doCheck = true;

  passthru.weztermPlugin = true;

  meta = {
    description = "Vim-style key mapping and hints for WezTerm";
    homepage = "https://github.com/sravioli/chord.wz";
    downloadPage = "https://github.com/sravioli/chord.wz";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
    platforms = lib.platforms.all;
  };
})
