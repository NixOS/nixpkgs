{
  buildNpmPackage,
  fetchFromGitHub,
  jq,
  lib,
  makeDesktopItem,
  nix-update-script,
  nwjs,
}:

buildNpmPackage (finalAttrs: {
  pname = "onlykey";
  version = "6.0.0";

  src = fetchFromGitHub {
    owner = "trustcrypto";
    repo = "OnlyKey-App";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VDavGZ4abY00BALcYirTQQTkGgZ4A6j89Pmn9Wahn7I=";
  };

  npmDepsHash = "sha256-jOyolgwz+yCjvQ1uCiZC6oRbsoqQXzxKbJLgl3Un87s=";

  # when installing packages, nw tries to download nwjs in its postInstall
  # script. The native toolchain (esbuild, rollup, tailwind oxide) ships
  # prebuilt binaries as optional dependencies, so nothing else needs scripts.
  npmFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [ jq ];

  # The app updater fetches upstream's .deb, which is useless for a Nix
  # install; default the app update check to off (it can still be enabled
  # in the settings). Firmware update checks are left untouched.
  postPatch = ''
    substituteInPlace src/desktop/userPreferences.ts \
      --replace-fail "  autoUpdate: true," "  autoUpdate: false,"
    substituteInPlace userPreferences.cjs \
      --replace-fail \
        "function defaultForKey(_key) {
      return true;" \
        "function defaultForKey(_key) {
      return _key !== 'autoUpdate';"
  '';

  desktopItem = makeDesktopItem {
    name = "onlykey";
    exec = "onlykey";
    icon = "onlykey";
    desktopName = "OnlyKey";
    comment = finalAttrs.meta.description;
    categories = [ "Utility" ];
    startupWMClass = "OnlyKey";
    terminal = false;
  };

  # Mirrors buildProductionPackageJson / copyAppPayloadFromRepo in
  # scripts/release.mjs, which assembles the app.nw payload for releases.
  installPhase = ''
    runHook preInstall

    app="$out/share/onlykey"
    mkdir -p "$app/resources"
    cp -r dist icon.png userPreferences.cjs desktopBg.cjs desktopInject.js loginAutostart.cjs "$app/"
    cp resources/ok-tray-logo.png "$app/resources/"

    # Vite bundles everything except the modules the app require()s at
    # runtime; ship only those, using upstream's own closure computation.
    node --input-type=module -e '
      import fs from "node:fs";
      import { runtimeDependencyClosure, verifyStagedRuntimeDeps } from "./scripts/release.mjs";
      const app = process.argv[1];
      const lock = JSON.parse(fs.readFileSync("package-lock.json", "utf8"));
      for (const key of runtimeDependencyClosure(lock)) {
        fs.cpSync(key, `''${app}/''${key}`, { recursive: true });
      }
      verifyStagedRuntimeDeps(app);
    ' "$app"
    rm -rf "$app"/node_modules/*/bin

    jq '{
      name, productName, version, version_name, description,
      main: "dist/index.html",
      "chromium-args": .["chromium-args"],
      window: (.window + { toolbar: false })
    }' package.json > "$app/package.json"

    install -Dm644 resources/onlykey_logo_128.png "$out/share/icons/hicolor/128x128/apps/onlykey.png"
    install -Dm644 resources/onlykey_logo_48.png "$out/share/icons/hicolor/48x48/apps/onlykey.png"
    install -Dm644 resources/onlykey_logo_16.png "$out/share/icons/hicolor/16x16/apps/onlykey.png"
    ln -s "${finalAttrs.desktopItem}/share/applications" "$out/share/applications"

    makeWrapper ${lib.getExe' nwjs "nw"} "$out/bin/onlykey" \
      --add-flags "$app"

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Setup and configure OnlyKey";
    homepage = "https://github.com/trustcrypto/OnlyKey-App";
    changelog = "https://github.com/trustcrypto/OnlyKey-App/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "onlykey";
    inherit (nwjs.meta) platforms;
  };
})
