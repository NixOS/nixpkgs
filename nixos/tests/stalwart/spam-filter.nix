# change the priority of a packaged spam filter rule
{ config, pkgs, ... }:

let
  stalwart = config.services.stalwart;
in
{
  environment.systemPackages = [
    pkgs.jq
    stalwart.provision.package
  ];

  specialisation.changed-spam-filter.configuration = {
    services.stalwart.provision.singletons.SpamSettings.spamFilterRulesUrl =
      let
        changed =
          pkgs.runCommand "changed-spam-filter"
            {
              nativeBuildInputs = [ pkgs.jq ];
            }
            ''
              mkdir $out
              zcat ${stalwart.package.spam-filter}/spam-filter-rules.json.gz \
                | jq '(.SpamRule[] | select(.name == "STWT_SHORT_BAD_HEADERS") | .priority) = 1234' \
                | gzip -n > $out/spam-filter-rules.json.gz
            '';
      in
      "file://${changed}/spam-filter-rules.json.gz";
  };
}
