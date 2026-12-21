{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wonderbrushed";
  version = "0.45";

  src = fetchFromGitHub {
    owner = "Bhavneeth-Games";
    repo = "Wonderbrushed";
    rev = "v${finalAttrs.version}";
    hash = "sha256-E5Wkm2O17PzRxt9oQcNuUpeRINpkCFowmHhT1svWNjo=";
  };

  nativeBuildInputs = [ gtk3 ];

  strictDeps = true;
  __structuredAttrs = true;

  dontBuild = true;
  dontDropIconThemeCache = true;

  installPhase = ''
    runHook preInstall

    theme=$out/share/icons/Wonderbrushed
    mkdir -p "$theme"
    cp -r * "$theme/"

    # Drop the upstream design/reference material.
    rm -rf "$theme/Reference" "$theme/Resources"
    find "$theme" -type d -name "Original Files" -prune -exec rm -rf {} +

    # gtk-update-icon-cache's validator only accepts printable ASCII names
    # without spaces. Remove files whose names would make cache generation fail.
    find "$theme" \( -type f -o -type l \) -print0 | while IFS= read -r -d "" f; do
      [ -z "$(basename "$f" | LC_ALL=C tr -d "[:graph:]")" ] || rm -f "$f"
    done

    gtk-update-icon-cache --force "$theme"

    runHook postInstall
  '';

  meta = {
    description = "KDE icon pack featuring colorful, chalky icons";
    homepage = "https://github.com/Bhavneeth-Games/Wonderbrushed";
    license = lib.licenses.cc-by-sa-40;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ ZariTen ];
  };
})
