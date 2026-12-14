{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  electron,
  makeWrapper,
  perl,
  wl-clipboard,
}:

buildNpmPackage rec {
  pname = "pairview";
  version = "0.4.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "LittleWhole";
    repo = "pairview";
    rev = "v${version}";
    hash = "sha256-biOyXOntavZuuSO50tGPZrcEJnxKzUwwpauTxL2PWvA=";
  };

  npmDepsHash = "sha256-bodocMRg3nArn8wxAlPRG+/WpI4qi6+/MMGXA74df3g=";
  ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
  nativeBuildInputs = [ makeWrapper ];

  buildPhase = ''
    runHook preBuild
    npm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/pairview $out/bin $out/share/applications $out/share/icons/hicolor/512x512/apps $out/share/metainfo $out/share/licenses/pairview
    cp -r out package.json resources $out/share/pairview/
    npm prune --omit=dev
    cp -r node_modules $out/share/pairview/
    makeWrapper ${electron}/bin/electron $out/bin/pairview \
      --add-flags "$out/share/pairview" \
      --prefix PATH : ${
        lib.makeBinPath [
          perl
          wl-clipboard
        ]
      }
    cp resources/pairview.desktop $out/share/applications/pairview.desktop
    substituteInPlace $out/share/applications/pairview.desktop \
      --replace-fail "Exec=pairview" "Exec=$out/bin/pairview"
    cp resources/icon.png $out/share/icons/hicolor/512x512/apps/pairview.png
    cp resources/app.pairview.desktop.metainfo.xml $out/share/metainfo/
    cp LICENSE $out/share/licenses/pairview/LICENSE
    runHook postInstall
  '';

  meta = {
    description = "Fast paired RAW and JPEG photo viewer";
    homepage = "https://github.com/LittleWhole/pairview";
    changelog = "https://github.com/LittleWhole/pairview/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.littlewhole ];
    mainProgram = "pairview";
    platforms = lib.platforms.linux;
  };
}
