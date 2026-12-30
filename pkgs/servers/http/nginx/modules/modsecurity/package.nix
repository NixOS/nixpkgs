{
  fetchFromGitHub,
  lib,
  mkNginxPlugin,
  curl,
  geoip,
  libmodsecurity,
  libxml2,
  lmdb,
  yajl,
}:

mkNginxPlugin (finalAttrs: {
  pname = "modsecurity";
  version = "1.0.6";

  src = fetchFromGitHub {
    owner = "owasp-modsecurity";
    repo = "ModSecurity-nginx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JARMO2CdWa2r0YstkwW/0N27diO3igDEfazl4VFOxXo=";
  };

  buildInputs = [
    curl
    geoip
    libmodsecurity
    libxml2
    lmdb
    yajl
  ];

  meta = {
    description = "Open source, cross platform web application firewall (WAF)";
    homepage = "https://github.com/owasp-modsecurity/ModSecurity-nginx";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
