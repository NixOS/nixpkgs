{
  fetchFromGitHub,
  lib,
  mkNginxPlugin,
}:

mkNginxPlugin (finalAttrs: {
  pname = "cache-purge";
  version = "4.0.2";

  src = fetchFromGitHub {
    owner = "nginx-modules";
    repo = "ngx_cache_purge";
    tag = finalAttrs.version;
    hash = "sha256-StZWsatlHcDyIG+9rfgvsPk3V/7gRqxHGrHpO8MJWYk=";
  };

  meta = {
    description = "Adds ability to purge content from FastCGI, proxy, SCGI and uWSGI caches";
    homepage = "https://github.com/nginx-modules/ngx_cache_purge";
    license = lib.licenses.bsd2;
    maintainers = [ ];
  };
})
