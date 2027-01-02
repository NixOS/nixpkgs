{
  lib,
  fetchFromGitHub,
  python3Packages,
  gettext,
  gtk4,
  libadwaita,
  libshumate,
  protobufc,
  glib,
  gobject-introspection,
  wrapGAppsHook4,
  appstream,
  fontconfig,
  tzdata,
  makeFontsConf,
}:

python3Packages.buildPythonApplication rec {
  pname = "openexpress";
  version = "0.20.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "TomaszBojanowski";
    repo = pname;
    rev = "v${version}";
    sha256 = "h/Aypc9MQXaSm1Ln/73Koi2KsVWBjP5i9kdNI1NTn2s=";
  };

  build-system = with python3Packages; [ setuptools ];

  buildInputs = [
    gtk4
    libadwaita
    libshumate
    protobufc
    glib
  ];

  nativeBuildInputs = [
    appstream
    gettext
    gobject-introspection
    wrapGAppsHook4
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
    fontconfig
    tzdata
  ];

  dependencies = with python3Packages; [
    requests
    idna
    urllib3
    certifi
    charset-normalizer
    mutagen
    pygobject3
  ];

  # see packaging/flatpak/io.github.tomaszbojanowski.OpenExpress.yml
  postInstall = ''
    APPURI="io.github.tomaszbojanowski.OpenExpress"
    mkdir -p $out/share/applications

    # compile metainfo with translations
    python -m openexpress.catalogs

    python -c "from openexpress.desktop import desktop_entry; \
      print(desktop_entry('openexpress gui'), end=''')" \
      > "$out/share/applications/$APPURI.desktop"

    install -Dm644 "openexpress/data/$APPURI.svg" \
      "$out/share/icons/hicolor/scalable/apps/$APPURI.svg"

    install -Dm644 "openexpress/data/$APPURI-symbolic.svg" \
      "$out/share/icons/hicolor/symbolic/apps/$APPURI-symbolic.svg"

    for icon in openexpress/data/$APPURI-*-symbolic.svg; do
      install -Dm644 "$icon" \
        "$out/share/icons/hicolor/symbolic/apps/$(basename "$icon")"
    done

    install -Dm644 "openexpress/data/$APPURI.metainfo.xml" \
      "$out/share/metainfo/$APPURI.metainfo.xml"
  '';

  disabledTests = [
    # overwrites Pythonpath
    "test_the_record_of_the_last_sync_is_read_as_utf_8_whatever_the_locale"
    # depends on system specific performance
    "test_long_text_without_spaces_is_redacted_quickly"
  ];

  preCheck = ''
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ ]; }}
    export TZDIR="${tzdata}/share/zoneinfo"
  '';

  meta = {
    description = "Unofficial Garmin device manager";
    homepage = "https://openexpress.bojanowski.me";
    license = lib.licenses.gpl3Plus;
    longDescription = ''
      An unofficial Linux app for Garmin watches and bike computers:
      sync with Garmin Connect, software updates, maps,
      Connect IQ apps and music over USB.
    '';
    platforms = lib.platforms.linux;
    mainProgram = "openexpress";
    maintainers = with lib.maintainers; [ integeresting ];
  };
}
