{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "dasel";
  version = "3.12.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TomWright";
    repo = "dasel";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KivooQ5FsYKV8EVGLkpA4lstXnthB8i5SarsiPfyfa0=";
  };

  vendorHash = "sha256-yLolnDsmTK4rhSyuivSh4A3aCPpN7E5RgP8zP+6ip5w=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/tomwright/dasel/v3/internal.Version=v${finalAttrs.version}"
  ];

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    if [[ $($out/bin/dasel version) == "${finalAttrs.version}" ]]; then
      echo '{ "my": { "favourites": { "colour": "blue" } } }' \
        | $out/bin/dasel -i json 'my.favourites.colour = "red"' \
        | grep "red"
    else
      return 1
    fi
    runHook postInstallCheck
  '';

  meta = {
    description = "Query and update data structures from the command line";
    longDescription = ''
      Dasel (short for data-selector) allows you to query and modify data structures using selector strings.
      Comparable to jq / yq, but supports JSON, YAML, TOML and XML with zero runtime dependencies.
    '';
    homepage = "https://github.com/TomWright/dasel";
    changelog = "https://github.com/TomWright/dasel/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "dasel";
    maintainers = with lib.maintainers; [ _0x4A6F ];
  };
})
