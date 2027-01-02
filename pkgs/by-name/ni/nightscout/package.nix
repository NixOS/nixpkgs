{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  nixosTests,
}:
buildNpmPackage (finalAttrs: {
  pname = "nightscout";
  version = "15.0.9";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nightscout";
    repo = "cgm-remote-monitor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4MsnLAr7XbAXJXxmXuKADv7oc7L98gDzUbjrEN4faFo=";
  };

  patches = [
    ./package-lock-fix.patch
  ];

  npmDepsHash = "sha256-eiYUYEvr59A4Kgd53GpPGML8wYis1oe1KefIFlX2bL0=";
  npmPackFlags = [ "--ignore-scripts" ];
  npmBuildScript = "bundle";

  postPatch = ''
    # Do not generate the signing key.
    substituteInPlace package.json \
      --replace-fail "node bin/generateRandomString.js >node_modules/.cache/_ns_cache/randomString" "true"

    # Instead, fetch the key from a file passed through the environment.
    substituteInPlace lib/server/enclave.js \
      --replace-fail \
        "readKey('randomString')" \
        "fs.readFileSync(process.env.JWT_SECRET_FILE, 'utf-8').trim()"
  '';

  postInstall = ''
    makeWrapper ${lib.getExe nodejs} $out/bin/nightscout \
      --add-flags "$out/lib/node_modules/nightscout/lib/server/server.js" \
      --chdir "$out/lib/node_modules/nightscout" \
      --set-default NODE_ENV production
  '';

  passthru = {
    updateScript = ./update.sh;
    tests = { inherit (nixosTests) nightscout; };
  };

  meta = {
    description = "Web-based continuous glucose monitoring system for remote access to real-time glucose data";
    homepage = "https://github.com/nightscout/cgm-remote-monitor";
    mainProgram = "nightscout";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ bddvlpr ];
  };
})
