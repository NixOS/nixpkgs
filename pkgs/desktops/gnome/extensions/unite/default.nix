{
  lib,
  stdenvNoCC,
  gnome-shell,
  fetchFromGitHub,
  xprop,
  glib,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gnome-shell-extension-unite";
  version = "86";

  src = fetchFromGitHub {
    owner = "hardpixel";
    repo = "unite-shell";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CTMqS0hBXLbzWFWjomFDXa8M0uH1TIbYivzce3rHjTM=";
  };

  passthru = {
    extensionUuid = "unite@hardpixel.eu";
    extensionPortalSlug = "unite";
  };

  nativeBuildInputs = [ glib ];

  buildInputs = [ xprop ];

  buildPhase = ''
    runHook preBuild
    glib-compile-schemas --strict --targetdir="unite@hardpixel.eu/schemas/" "unite@hardpixel.eu/schemas"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/gnome-shell/extensions
    cp -r "unite@hardpixel.eu" $out/share/gnome-shell/extensions
    runHook postInstall
  '';

  meta = {
    description = "Unite is a GNOME Shell extension which makes a few layout tweaks to the top panel and removes window decorations to make it look like Ubuntu Unity Shell";
    license = lib.licenses.gpl3Only;
    homepage = "https://github.com/hardpixel/unite-shell";
    broken = lib.versionOlder gnome-shell.version "3.32";
  };
})
