{
  buildNpmPackage,

  pname,
  version,
  src,
  npmDepsHash,
}:

buildNpmPackage {
  inherit version npmDepsHash;
  pname = "${pname}-backend";

  src = "${src}/backend";

  # The upstream lockfile is missing `resolved` and `integrity` fields for many
  # packages (a known npm bug, see https://github.com/npm/cli/issues/6301).
  # Use a regenerated lockfile with all fields populated.
  #
  # Upstream hardcodes the listen address to 0.0.0.0; make it follow $HOST so
  # the module's `host` option takes effect.
  postPatch = ''
    cp ${./backend-package-lock.json} package-lock.json

    substituteInPlace src/server.ts \
      --replace-fail "app.listen(PORT, '0.0.0.0'," "app.listen(PORT, process.env.HOST || '0.0.0.0'," \
      --replace-fail 'listening on 0.0.0.0:' 'listening on ''${process.env.HOST || "0.0.0.0"}:'
  '';

  npmBuildScript = "build";

  installPhase = ''
    runHook preInstall

    npm prune --omit=dev --no-save

    mkdir -p $out/opt
    cp -r dist package.json $out/opt/
    cp -r node_modules $out/opt/

    runHook postInstall
  '';
}
