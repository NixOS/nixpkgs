{
  stdenv,
  maven,
  lib,
  fetchFromGitHub,
  pname,
  module,
  description,
}:
maven.buildMavenPackage (finalAttrs: {
  inherit pname;
  version = "26.6.5";

  src = fetchFromGitHub {
    owner = "netzbegruenung";
    repo = "keycloak-mfa-plugins";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SR0jnnS7zz0c9hyXkNw/p+fT2lfUTzHWDfpIRskSneQ=";
  };

  mvnHash =
    let
      mvnHashes = {
        "aarch64-darwin" = "sha256-r0raW9lA4QNVw8TO6BWTGY7n5nH0d+rv7VD6zE84Xj8=";
        "aarch64-linux" = "sha256-fhYw0FYOL7TC2lHZzUcKYJ+FdfVzkcx7ZldMWlcaCCw=";
        "x86_64-linux" = "sha256-6c0TRrv9mK/cHcmu6gP0x2zx3rNcCgQ90iVXJgTYL84=";
      };
    in
    mvnHashes.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 ${module}/target/netzbegruenung.${module}-v${finalAttrs.version}.jar $out/${pname}.jar
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/netzbegruenung/keycloak-mfa-plugins";
    changelog = "https://github.com/netzbegruenung/keycloak-mfa-plugins/releases/tag/v${finalAttrs.version}";
    inherit description;
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ anish ];
  };
})
