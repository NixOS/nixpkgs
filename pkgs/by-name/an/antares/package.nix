{
  fetchFromGitHub,
  lib,
  buildNpmPackage,
  electron,
  nodejs_26,
  makeDesktopItem,
  copyDesktopItems,
  fetchpatch2,
}:

buildNpmPackage rec {
  pname = "antares";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "antares-sql";
    repo = "antares";
    tag = "v${version}";
    hash = "sha256-CQUAFVvVs6csbxOrkG9z7/oQ6v+ZSB7xMocdVeYzWBI=";
  };

  npmDepsHash = "sha256-UQBB25StXno3utJX3mNZIC+K0hwtiQ2+NB8DVw+O0MA=";

  patches = [
    # Since version 0.7.28, package-lock is not updated properly so this patch update it to be able to build the package
    # This patch will probably be removed in the next version
    # If it does not build without it, you just need to do a npm update in the antares project and copy the patch
    # Backport of the following PR to 1.0.0, as develop has a different lockfile:
    # https://github.com/antares-sql/antares/pull/1092
    (fetchpatch2 {
      url = "https://github.com/hatch01/antares/commit/f5fe762e240992193cbad1c27e084e155fbd07df.patch?full_index=1";
      hash = "sha256-3g3mvAx5UA1RhKudwZxQpVt+hj27bYaGEmBGo2PCH14=";
    })
  ];

  nodejs = nodejs_26;

  buildInputs = [ nodejs_26 ];

  nativeBuildInputs = [
    copyDesktopItems
  ];

  npmBuildScript = "compile";
  npmRebuildFlags = [ "--ignore-scripts" ];

  installPhase = ''
    runHook preInstall
    npmInstallHook
    cp -rf dist/* $out/lib/node_modules/antares
    find -name "*.ts" | xargs rm -f
    makeWrapper ${lib.getExe electron} $out/bin/antares \
      --add-flags $out/lib/node_modules/antares/main.js
    for icon in assets/linux/*.png; do
      size=$(basename "$icon" .png)
      install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/antares.png"
    done
    runHook postInstall
  '';

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
  env.PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";

  desktopItems = [
    (makeDesktopItem {
      name = pname;
      desktopName = "Antares SQL";
      exec = pname;
      icon = pname;
      terminal = false;
      type = "Application";
      startupWMClass = pname;
      comment = "A modern, fast and productivity driven SQL client with a focus in UX";
      categories = [ "Development" ];
    })
  ];

  meta = {
    description = "Modern, fast and productivity driven SQL client with a focus in UX";
    homepage = "https://github.com/antares-sql/antares";
    changelog = "https://github.com/antares-sql/antares/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eymeric ];
  };
}
