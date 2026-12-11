{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
  hicolor-icon-theme,
}:

stdenvNoCC.mkDerivation rec {
  pname = "iconpack-jade";
  version = "1.25";

  src = fetchFromGitHub {
    owner = "madmaxms";
    repo = "iconpack-jade";
    rev = "v${version}";
    sha256 = "0pwz3l5i93s84iwkn1jq8a150ma96788a0n41xq2cgy00j8h8xh0";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gtk3
    hicolor-icon-theme # Setup hook symlinks inherited parent icon themes
  ];

  propagatedBuildInputs = [
    hicolor-icon-theme
  ];

  dontDropIconThemeCache = true;

  installPhase = ''
    mkdir -p $out/share/icons
    cp -a Jade* $out/share/icons

    # Upstream (unmaintained since 2021) ships symlinks to icons that don't exist
    find $out/share/icons -xtype l -delete

    for theme in $out/share/icons/*; do
      gtk-update-icon-cache $theme
    done
  '';

  meta = {
    description = "Icon pack based upon Faenza and Mint-X";
    homepage = "https://github.com/madmaxms/iconpack-jade";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.romildo ];
  };
}
