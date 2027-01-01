import ./generic.nix {
  version = "9.3.0";
  production = false;
  hash = "sha256-XNmJNNVbKNyVR1mvdsC/fJC1GHOa7KXAwnIn5x6rciM=";
  webVersion = "9.0.0";
  webHash = "sha256-BMHxGbljzTQOgRqFhWM+fDW8QcV4KBYGPEi64fzAuKI=";
  webPnpmDepsHash = "sha256-ZB3lWVe0lkDKlzeHmQKT+JsVWSpDHZ8FV5kOKOK26nY=";
  idpWebPnpmDepsHash = "sha256-k6CzXQuUMXWiUnviljRx1u1ApmORRZhdlUQBlgMh02I=";
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/op/opencloud/package.nix"
  ];
  # Fix hardcoded expiry date in test
  # Upstream PR: https://github.com/opencloud-eu/opencloud/pull/4510
  patches = [ ./2027.patch ];
}
