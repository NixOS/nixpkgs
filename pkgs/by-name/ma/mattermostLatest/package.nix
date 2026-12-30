{
  mattermost,
  ...
}@args:

mattermost.override (
  {
    latestVersionInfo = {
      # Latest, non-RC releases only.
      # If the latest is an ESR (Extended Support Release),
      # duplicate it here to facilitate the update script.
      # Note that the Mattermost package will prefer whichever is later of this one
      # or itself, in case the update script is lagging on one set of hashes.
      # See https://docs.mattermost.com/about/mattermost-server-releases.html
      # and make sure the version regex is up to date here.
      # Ensure you also check ../mattermost/package.nix for ESR releases.
      regex = "^v(12\\.[0-9]+\\.[0-9]+)$";
      version = "12.1.1";
      srcHash = "sha256-D/wA1T8oSJ48/+e/YdeL6rVc4h1Lo7aB9wuX0jS9N80=";
      vendorHash = "sha256-MVlDeoXPo2pHbaziZ+IF450qX0hxE9KrcVTajUp6WzA=";
      npmDepsHash = "sha256-7fcOfWpF/4WqiYCrojclazaNU+D7gZSL8IVrlTioN9Q=";
      autoUpdate = ./package.nix;
    };
  }
  // args
)
