{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  apacheHttpd,
  cjose,
  curl,
  jansson,
  openssl,
  pcre2,
  apr,
  aprutil,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mod_auth_openidc";
  version = "2.4.20.6";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OpenIDC";
    repo = "mod_auth_openidc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-q4wbk1KPvUHbtDn3Cj7bfVn9x3AFqb+QUWuFDEt1MtU=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = [
    apacheHttpd
    apr
    aprutil
    cjose
    curl
    jansson
    openssl
    pcre2
  ];

  configureFlags = [ "--with-apxs=${apacheHttpd.dev}/bin/apxs" ];

  installPhase = ''
    runHook preInstall
    module=$(find . -name mod_auth_openidc.so -print -quit)
    test -n "$module"
    install -Dm755 "$module" "$out/modules/mod_auth_openidc.so"
    runHook postInstall
  '';

  meta = {
    description = "OpenID Connect authentication module for Apache HTTP Server";
    homepage = "https://github.com/OpenIDC/mod_auth_openidc";
    maintainers = with lib.maintainers; [ abanksss ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
