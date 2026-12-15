# Aggregation registry for modular services, keyed by
# `<environment>.<pkg>.<service>`.
#
# Each service instance (matching `passthru.services.<name>`) gets an entry per
# supported environment. Today only the `system` (NixOS system) environment is
# provided; a future `user` environment sits alongside it.
#
# Every modular service is enumerated here - including those with no
# environment-specific configuration - so the directory advertises which
# services are supported on the NixOS system environment.
#
# An entry answers one of three things about its (service, environment) pair:
#
#   - registered, no `meta.unsupported`  - supported
#   - registered, `meta.unsupported` set - not possible, with a reason
#   - not registered                     - untested
#
# The third is the reason a service that cannot work here is still registered:
# leaving it out says only that nobody has tried. `meta.unsupported` is declared
# on the service interface itself (`lib/services/service.nix`), so environments
# outside nixpkgs state their own verdicts the same way.
#
# Entries are paths, not `import <path>`. A bare `import` yields a function,
# which carries no `_file`, so the module system attributes the variant to
# wherever the `deferredModule` was defined instead of to the variant's own
# file. See ./test.nix.
{
  system = {
    ghostunnel.default = ./ghostunnel/default/system.nix;
    snid.default = ./snid/default/system.nix;
    ktls-utils.default = ./ktls-utils/default/system.nix;
    autopush-rs = {
      autoconnect = ./autopush-rs/autoconnect/system.nix;
      autoendpoint = ./autopush-rs/autoendpoint/system.nix;
    };
    php.default = ./php/default/system.nix;
    holo-daemon.default = ./holo-daemon/default/system.nix;
    python-http-server.default = ./python-http-server/default/system.nix;
    git-pages.default = ./git-pages/default/system.nix;
    trailbase.default = ./trailbase/default/system.nix;
  };
}
