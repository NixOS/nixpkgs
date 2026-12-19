# Stalwart {#module-services-stalwart}

*Source:* {file}`modules/services/stalwart/default.nix`

*Upstream documentation:* <https://stalw.art/docs>

Stalwart is an open-source mail and collaboration server designed for the modern internet.

## Running Stalwart {#module-services-stalwart-usage}

To enable Stalwart, add the following to your {file}`configuration.nix`:
```nix
{
  services.stalwart = {
    enable = true;
    package = pkgs.stalwart_0_16;
    url = "https://mail.example.com/";
    admin = {
      enable = true;
      username = "admin";
    };
    credentials = {
      admin = "/run/credstore/stalwart-fallback-admin-password";
    };
    stateVersion = "26.11";
  };
}
```

Visit the public URL to sign in as the admin account and begin configuring your Stalwart instance.

### Databases {#module-services-stalwart-databases}

Other databases can be configured:
```nix
{
  services.stalwart.settings = {
    "@type" = "PostgreSql";
    host = "/var/run/postgresql";
    database = "stalwart";
    authUsername = "stalwart";
    authSecret."@type" = "None";
  };
  services.postgresql = {
    enable = true;
    ensureDatabase = [ "stalwart" ];
    ensureUsers = [
      {
        name = "stalwart";
        ensureDBOwnership = true;
      }
    ];
  };
}
```

For RocksDB, SQLite, FoundationDB, and MySQL, refer to [the `DataStore` object](https://stalw.art/docs/ref/object/data-store/).

## Recovery mode {#module-services-stalwart-recovery}

To enable recovery mode:
```nix
{
  services.stalwart.recovery = {
    enable = true;
    port = 8080;
  };
}
```
Recovery mode disables many checks and features that could cause problems with using Stalwart,
putting it into a state where you can use the {option}`services.stalwart.admin` account to fix it.

Do not use this in production.

## Bootstrap Mode {#module-services-stalwart-bootstrap}

Due to the mutable nature of the bootstrap mode, this mode isn't supported on NixOS.
Please follow the instructions above of one of the other available modes to setup & configure Stalwart.

## Declarative configuration {#module-services-stalwart-provision}

Use {option}`services.stalwart.provision` to declaratively configure your Stalwart instance:
```nix
{
  services.stalwart.provision =
    let
      variant = type: value: { "@type" = type; } // value;
    in
    {
      enable = true;
      urls = [ "http://127.0.0.1:8080/" ];
      singletons = {
        SystemSettings = {
          defaultHostname = "example.com";
          defaultDomainId = "#main-domain";
        };
      };
      objects = {
        NetworkListener = {
          reconcile = true;
          match = [ "name" ];
          objects = {
            listener-mgmt = {
              name = "management";
              protocol = "http";
              bind = [ "[::]:8080" ];
              implicitTls = false;
            };
            listener-smtp-relay = {
              name = "relay";
              protocol = "smtp";
              bind = [ "[::]:25" ];
              implicitTls = false;
            };
            listener-smtp-submission = {
              name = "submission";
              protocol = "smtp";
              bind = [ "[::]:465" ];
              implicitTls = true;
            };
            listener-imap = {
              name = "imap";
              protocol = "imap";
              bind = [ "[::]:993" ];
              implicitTls = true;
            };
            listener-pop3 = {
              name = "pop3";
              protocol = "pop3";
              bind = [ "[::]:995" ];
              implicitTls = true;
            };
            listener-sieve = {
              name = "sieve";
              protocol = "manageSieve";
              bind = [ "[::]:4190" ];
              implicitTls = false;
            };
          };
        };
        Domain = {
          reconcile = true;
          match = [ "name" ];
          objects = {
            main-domain = {
              isEnabled = true;
              name = "example.com";

              catchAllAddress = "all@example.com";
              reportAddressUri = "mailto:postmaster";
              subAddressing = variant "Enabled" { };

              dnsManagement = variant "Manual" { };
              certificateManagement = variant "Manual" { };
              dkimManagement = variant "Automatic" (
                let
                  days2millis = days: days * 24 * 60 * 60 * 1000;
                in
                {
                  selectorTemplate = "v{version}-{algorithm}-{date-%Y%m%d}";
                  rotateAfter = days2millis 90;
                  retireAfter = days2millis 7;
                  deleteAfter = days2millis 30;
                }
              );
            };
          };
        };
        Account = {
          reconcile = false;
          match = [
            "name"
            "domainId"
          ];
          objects = {
            user-nixos = variant "User" {
              name = "nixos";
              domainId = "#main-domain";
              memberGroupIds = [ "#group-admin" ];
            };
            group-admin = variant "Group" {
              name = "admin";
              domainId = "#main-domain";
              description = "Administrators";
              roles = variant "Administrator" { };
              aliases = [
                {
                  enabled = true;
                  name = "postmaster";
                  domainId = "#main-domain";
                }
              ];
            };
          };
        };
      };
    };
  networking.firewall.allowedTCPPorts = [
    8080
    25
    465
    993
    995
    4190
  ];
}
```

Be careful with reconciling, any object not explicitly defined in an object set will be deleted after a reconcile operation.
Consider {option}`services.stalwart.provision.objects.<name>.scope` if you need to reconcile some objects of a set without affecting others.

A list of every object/singleton and their properties may be found [here](https://stalw.art/docs/ref/).

### Web interface and spam filter rules {#module-services-stalwart-bundled-files}

When {option}`services.stalwart.provision` is enabled, Stalwart gets its web interface and its spam filter rules from {option}`services.stalwart.package`.
Without it, Stalwart uses the URLs in its own settings, which by default download these files from GitHub.

To use the upstream downloads with {option}`services.stalwart.provision`, set the URLs to the defaults of Stalwart:

```nix
{
  services.stalwart.provision = {
    # for Stalwart 0.16, use `v1.0.11` instead of `v2`
    objects.Application.objects.webui.resourceUrl =
      "https://github.com/stalwartlabs/webui/releases/download/v2/webui.zip";
    singletons.SpamSettings.spamFilterRulesUrl = "https://github.com/stalwartlabs/spam-filter/releases/latest/download/spam-filter-rules.json.gz";
  };
}
```

You can also set only one of the two URLs, for example to get the latest spam filter rules but keep the packaged web interface.

Each time the configuration is provisioned, Stalwart gets the files of all enabled web applications and the spam filter rules again, unless {option}`services.stalwart.provision.reloadSettings` is `false`.
If `spamFilterRulesUrl` is `null`, Stalwart does not get spam filter rules.

An update of the spam filter rules has these effects on your own changes:

- Stalwart keeps the scores of existing spam tags, and keeps disabled rules, DNSBL servers and HTTP lookups disabled.
- Stalwart replaces all other changes to objects from the rules file, also if you declare these objects in {option}`services.stalwart.provision.objects`.
- Stalwart adds objects from the rules file again if you deleted them. Disable a rule instead of deleting it.
- Stalwart does not change objects that are not in the rules file.

Stalwart does not get new rules between two provisioning runs.
To get them, for example if you use the URL of the latest upstream rules, use `stalwart-cli` as an administrator:

```ShellSession
$ stalwart-cli --url http://localhost:8080 --user admin create Task/SpamFilterMaintenance --field maintenanceType=updateRules
```

Stalwart starts before its configuration is provisioned, so on the first start it tries to download the upstream files from GitHub, also if the URLs are set to the packaged files.

### Enterprise {#module-services-stalwart-enterprise}

To configure Stalwart with an enterprise license, enable enterprise mode and put your license information in the Enterprise singleton:
```nix
{
  services.stalwart.provision = {
    enterprise = true;
    singletons.Enterprise = {
      licenseKey = {
        "@type" = "File";
        filePath = "/path/to/enterprise-api-key";
      };
    };
  };
}
```

### Proxying {#module-services-stalwart-proxying}

If Stalwart is running behind a reverse proxy like Nginx or Caddy, ensure that the proxy is configured to set the `X-Forwarded-For` header to the correct value, and configure Stalwart to accept that:
`services.stalwart.provision.singletons.Http.useXForwarded = true;`

Nginx
: `services.nginx.recommendedProxySettings = true;`

Caddy
: Caddy's reverse proxy automatically sets `X-Forwarded-For`

## Upgrading {#module-services-stalwart-upgrading}

Stalwart has undergone some breaking changes between versions:

### 0.16.27 -> 1.0 {#module-services-stalwart-upgrading-1.0}

Stalwart underwent minor breaking changes in version 1.0, use the [the `stalwart-migrate` tool](https://stalw.art/docs/migration/upgrade-0-16/) to upgrade.

### 0.15.x -> 0.16.x {#module-services-stalwart-upgrading-0.16}

Stalwart underwent major breaking changes in version 0.16, please refer to [the upgrade guide](https://github.com/stalwartlabs/stalwart/blob/main/UPGRADING/v0_16.md) for more info.
