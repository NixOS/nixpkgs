{ runTest }:

{
  extensions = runTest ./extensions.nix;
  http-auth = runTest ./http-auth.nix;
  httpd = runTest ./httpd.nix;
  none-auth = runTest ./none-auth.nix;
  oidc = runTest ./oidc.nix;
  pgsql = runTest ./pgsql.nix;
  nginx-sqlite = runTest ./nginx-sqlite.nix;
  caddy-sqlite = runTest ./caddy-sqlite.nix;
  updater = runTest ./updater.nix;
}
