{
  lib,
  fetchFromGitHub,
  unrar-free,
  glib,
  gnome,
  p7zip,
  webp-pixbuf-loader,
  wrapGAppsHook4,
  libadwaita,
  libnotify,
  gobject-introspection,
  writableTmpDirAsHomeHook,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "nomm";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.15.2";
=======
<<<<<<< HEAD
  version = "0.15.2";
=======
  version = "0.16.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.16.0";
=======
  version = "0.15.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NOMM-Team";
    repo = "nomm-app";
    tag = "${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-o9S6Eg2WRzlp6wMnlvM/8jsT7KtoSuwZXZJYRV91iGU=";
=======
<<<<<<< HEAD
    hash = "sha256-o9S6Eg2WRzlp6wMnlvM/8jsT7KtoSuwZXZJYRV91iGU=";
=======
    hash = "sha256-RTggA+qDvaTzbb9gkKqxbDWI/vCRPPeTSgHXuLEc7XA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-RTggA+qDvaTzbb9gkKqxbDWI/vCRPPeTSgHXuLEc7XA=";
=======
    hash = "sha256-o9S6Eg2WRzlp6wMnlvM/8jsT7KtoSuwZXZJYRV91iGU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace src/nomm/gui/dashboard.py \
    --replace-fail 'rarfile.UNRAR_TOOL = "/app/bin/unrar"' \
    'rarfile.UNRAR_TOOL = "${lib.getExe unrar-free}"'
    substituteInPlace src/nomm/core/archive_manager.py \
    --replace-fail 'rarfile.UNRAR_TOOL = "/app/bin/unrar"' \
    'rarfile.UNRAR_TOOL = "${lib.getExe unrar-free}"'
    substituteInPlace src/nomm/gui/application.py \
    --replace-fail "LOCALE_DIR = '/app/share/locale'" \
    "LOCALE_DIR = '${placeholder "out"}/share/locale'"
  '';

  buildInputs = [
    libadwaita
    libnotify
  ];

  nativeBuildInputs = [
    wrapGAppsHook4
    gobject-introspection
    writableTmpDirAsHomeHook
  ];

  build-system = [
    python3Packages.setuptools-scm
  ];

  propagatedBuildInputs = with python3Packages; [
    pygobject3
    requests
    vdf
    pyyaml
    rarfile
    dulwich
    packaging
  ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=(
        "''${gappsWrapperArgs[@]}"
        --set PATH ${
          lib.makeBinPath [
            glib.dev # glib-compile-resources
            p7zip # 7z
          ]
        }
    )
  '';

  postInstall = ''
    install -Dm644 build/flatpak/moe.nomm.Nomm.desktop $out/share/applications/moe.nomm.Nomm.desktop
    install -Dm644 build/flatpak/moe.nomm.Nomm.metainfo.xml $out/share/metainfo/moe.nomm.Nomm.metainfo.xml
    install -Dm644 assets/icons/nomm-logo.svg $out/share/icons/hicolor/scalable/apps/moe.nomm.Nomm.svg
    install -d $out/share/nomm
    cp src/nomm/*.yaml $out/${python3Packages.python.sitePackages}/..
    cp release_bites.yaml $out/${python3Packages.python.sitePackages}/..
    install -d $out/share/icons/hicolor/scalable/actions
    cp -r assets/icons/*.svg $out/share/icons/hicolor/scalable/actions/
    find locale -name "*.po" | while read -r po; do
      language_code=$(basename "$po" .po)
      install -d "$out/share/locale/$language_code/LC_MESSAGES"
      msgfmt "$po" -o "$out/share/locale/$language_code/LC_MESSAGES/moe.nomm.Nomm.mo"
    done
  ''
  # Fix broken images
  + ''
    export GDK_PIXBUF_MODULE_FILE="${
      gnome._gdkPixbufCacheBuilder_DO_NOT_USE {
        extraLoaders = [
          webp-pixbuf-loader
        ];
      }
    }"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/nomm --help
    runHook postInstallCheck
  '';

  meta = {
    description = "Native mod manager for Linux";
    homepage = "https://github.com/NOMM-Team/nomm-app";
    maintainers = with lib.maintainers; [ lethargii ];
    changelog = "https://github.com/NOMM-Team/nomm-app/releases";
    license = lib.licenses.gpl3Only;
    mainProgram = "nomm";
    platforms = lib.platforms.linux;
  };
})
