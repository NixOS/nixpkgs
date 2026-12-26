{
  lib,
  fetchFromGitHub,
  buildGoModule,
  wrapGAppsHook3,
  pkg-config,
  glib,
  gobject-introspection,
  gtk3,
  gdk-pixbuf,
  gettext,
  librsvg,
}:

buildGoModule (finalAttrs: {
  pname = "ymuse";
  version = "0.23";

  src = fetchFromGitHub {
    owner = "yktoo";
    repo = "ymuse";
    rev = "v${finalAttrs.version}";
    hash = "sha256-RGqp+O3OnLKCGsdh6Hx6PnT+IW9a5mFWbWU7qo4y1mo=";
  };

  vendorHash = "sha256-BopxkndkJGCauHnUUoW3MCb+EX2aOVcFqp8w1YPWStA=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
    glib
    gobject-introspection
    gdk-pixbuf
    gettext
  ];

  buildInputs = [
    gtk3
    librsvg
  ];

  postInstall = ''
    install -Dm644 ./resources/com.yktoo.ymuse.desktop -t $out/share/applications
    install -Dm644 ./resources/metainfo/com.yktoo.ymuse.metainfo.xml -t $out/share/metainfo
    cp -r ./resources/icons $out/share

    app_id="ymuse"
    find ./resources/i18n -type f -name '*.po' |
    while read file; do
        # Language is the filename without the extension
        lang="$(basename "$file")"
        lang="''${lang%.*}"

        # Create the target dir if needed
        target_dir="$out/share/locale/$lang/LC_MESSAGES"
        mkdir -p "$target_dir"

        # Compile the .po into a .mo
        echo "Compiling $file" into "$target_dir/$app_id.mo"
        msgfmt "$file" -o "$target_dir/$app_id.mo"
    done
  '';

  # IDK how to deal with tests that open up display.
  doCheck = false;

  meta = {
    homepage = "https://yktoo.com/en/software/ymuse/";
    description = "GTK client for Music Player Daemon (MPD)";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "ymuse";
    platforms = lib.platforms.unix;
  };
})
