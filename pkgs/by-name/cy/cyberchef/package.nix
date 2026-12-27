{
  lib,
  buildNpmPackage,
  copyDesktopItems,
  fetchFromGitHub,
  makeDesktopItem,
  nix-update-script,
  nodejs_24,
}:

buildNpmPackage (finalAttrs: {
  pname = "cyberchef";
  version = "11.2.0";

  src = fetchFromGitHub {
    owner = "gchq";
    repo = "CyberChef";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T7V+DifT1gwWCQ3JOrXDefFlcewvLHXB6tpElY5xuo4=";
  };

  npmDepsHash = "sha256-9F+lCrLocgo8Y2QoHtH/46Ec89WzGrLyEHBBe3pDxP4=";

  # package.json requires node >=24 <25
  nodejs = nodejs_24;

  nativeBuildInputs = [ copyDesktopItems ];

  # Only used by the browser tests
  env.CHROMEDRIVER_SKIP_DOWNLOAD = "true";

  # The build embeds the current time, use the release date instead
  postPatch = ''
    substituteInPlace Gruntfile.js \
      --replace-fail 'grunt.template.today(' \
        'grunt.template.date(new Date(process.env.SOURCE_DATE_EPOCH * 1000), '
    substituteInPlace webpack.config.js \
      --replace-fail 'new Date()' 'new Date(process.env.SOURCE_DATE_EPOCH * 1000)'
  '';

  preBuild = ''
    releaseDate=$(sed -nE 's/^##+ \[${lib.escapeRegex finalAttrs.version}\] - ([0-9-]+)$/\1/p' CHANGELOG.md)
    if [ -z "$releaseDate" ]; then
      echo "no release date for ${finalAttrs.version} in CHANGELOG.md" >&2
      exit 1
    fi
    export SOURCE_DATE_EPOCH=$(date -u -d "$releaseDate" +%s)
  '';

  # The "prod" task without linting and creating the release zip. The
  # postinstall script patches dependencies and is not run by npmConfigHook.
  buildPhase = ''
    runHook preBuild

    npm run postinstall
    npx grunt \
      clean:config exec:generateConfig findModules webpack:web copy:standalone

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # The standalone page replaces the regular one, which links to the release zip
    rm build/prod/index.html{,.gz,.br} build/prod/BundleAnalyzerReport.html
    mv "build/prod/CyberChef_v${finalAttrs.version}.html" build/prod/index.html

    mkdir -p $out/share $out/bin
    cp -r build/prod $out/share/cyberchef

    cat <<INI > $out/bin/cyberchef
    #!/bin/sh
    xdg-open $out/share/cyberchef/index.html
    INI
    chmod +x $out/bin/cyberchef

    install -Dm444 src/web/static/images/cyberchef-512x512.png \
      $out/share/icons/hicolor/512x512/apps/cyberchef.png

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "cyberchef";
      desktopName = "Cyberchef";
      exec = "cyberchef";
      icon = "cyberchef";
      comment = "Cyber Swiss Army Knife for encryption, encoding, compression and data analysis";
      categories = [ "Development" ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cyber Swiss Army Knife for encryption, encoding, compression and data analysis";
    homepage = "https://gchq.github.io/CyberChef";
    changelog = "https://github.com/gchq/CyberChef/blob/v${finalAttrs.version}/CHANGELOG.md";
    maintainers = with lib.maintainers; [
      sebastianblunt
      aldenparker
    ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
  };
})
