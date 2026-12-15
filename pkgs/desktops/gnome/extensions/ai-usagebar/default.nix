{
  lib,
  stdenvNoCC,
  ai-usagebar,
  glib,
  nodejs,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gnome-shell-extension-ai-usagebar";
  inherit (ai-usagebar) version src;

  __structuredAttrs = true;

  sourceRoot = "${finalAttrs.src.name}/gnome-extension";

  nativeBuildInputs = [ glib ];
  nativeCheckInputs = [ nodejs ];

  postPatch = ''
    substituteInPlace command.js prefs.js \
      --replace-fail "GLib.find_program_in_path('ai-usagebar')" \
                     "'${lib.getExe ai-usagebar}'"
    substituteInPlace extension.js prefs.js \
      --replace-fail "GLib.find_program_in_path('ai-usagebar-tui')" \
                     "'${lib.getExe' ai-usagebar "ai-usagebar-tui"}'"
  '';

  buildPhase = ''
    runHook preBuild
    glib-compile-schemas --strict schemas
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    node --test *.test.mjs
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    dest="$out/share/gnome-shell/extensions/${finalAttrs.passthru.extensionUuid}"
    install -Dm644 -t "$dest" metadata.json stylesheet.css
    find . -maxdepth 1 -name '*.js' -exec install -Dm644 -t "$dest" {} +
    install -Dm644 -t "$dest/icons" icons/*.svg
    install -Dm644 -t "$dest/schemas" schemas/*

    runHook postInstall
  '';

  passthru = {
    extensionUuid = "ai-usagebar@akitaonrails.github.io";
    extensionPortalSlug = "ai-usagebar";
  };

  meta = {
    description = "AI plan usage indicator and desktop widget for GNOME Shell";
    homepage = "https://github.com/akitaonrails/ai-usagebar/tree/main/gnome-extension";
    inherit (ai-usagebar.meta) changelog license;
    maintainers = with lib.maintainers; [ dyegoaurelio ];
    platforms = lib.platforms.linux;
  };
})
