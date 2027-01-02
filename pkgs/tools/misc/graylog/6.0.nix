{ callPackage, lib, ... }:
let
  buildGraylog = callPackage ./graylog.nix { };
in
buildGraylog {
  version = "6.0.14";
  hash = "sha256-PH3xAO4bb5SvcqZoRoQeRaIBZdGfoRd3Kcnr603hYaI=";
  maintainers = with lib.maintainers; [ bbenno ];
  license = lib.licenses.sspl;
  knownVulnerabilities = [
    "Graylog 6.0 is end of life"
    "CVE-2026-142307: any user can stop or remove Data Nodes"
    "GHSA-w9wq-g358-3x8g: privilege escalation via user management"
    "GHSA-f333-7vgf-m2jf: privilege escalation via role assignment"
    "CVE-2026-55841: message field injection in the Fortigate parser"
    "GHSA-q9q2-3ppx-mwqf: stored cross-site scripting"
    "Further advisories: https://github.com/Graylog2/graylog2-server/security/advisories"
  ];
}
