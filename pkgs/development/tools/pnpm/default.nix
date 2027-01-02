{
  lib,
  callPackage,
  fetchpatch,
}:
let
  inherit (lib) mapAttrs' nameValuePair;

  variants = {
    # 10.29.3 made a breaking change: https://github.com/pnpm/pnpm/issues/10601.
    # Pnpm packages that depend on electron builder must be upgraded to 26.8.2 or newer
    # otherwise a runtime error will occur when launching the application.
    "10_29_2" = {
      version = "10.29.2";
      hash = "sha256-hAL2daH0zJ1PJ7v6s1wtSi4dfrATHfA9rQlhnoZnTQw=";
      knownVulnerabilities = [
        "CVE-2026-48995"
        "CVE-2026-50014"
        "CVE-2026-50015"
        "CVE-2026-50016"
        "CVE-2026-50017"
        "CVE-2026-50573"
        "CVE-2026-55699"
        "CVE-2026-59194"
        "CVE-2026-59195"
        "CVE-2026-59196"
        "CVE-2026-82392"
        "CVE-2026-82393"
      ];
    };
    # 10.34.1 made a breaking change that causes
    # ERR_PNPM_MISSING_TARBALL_INTEGRITY error for some packages.
    "10_34_0" = {
      version = "10.34.0";
      hash = "sha256-WOFDJYhx31FYm2UcBiBdq+xIdmpdu6PCWZm2m1C+WY4=";
      knownVulnerabilities = [
        "CVE-2026-55487"
        "CVE-2026-55698"
        "CVE-2026-55180"
        "CVE-2026-55697"
        "CVE-2026-59194"
        "CVE-2026-59195"
        "CVE-2026-59196"
        "CVE-2026-82392"
        "CVE-2026-82393"
      ];
    };
    "10" = {
      version = "10.34.7";
      hash = "sha256-xyn2U44AXSNIiZEEZv0cTESv+wso6obZP8+IqhrvppQ=";
    };
    "11" = {
      version = "11.27.0";
      hash = "sha256-QKMlFaJVB/jyJt+74lOA4vBTlEwuzGTAwcuYtBy7ke8=";
      knownVulnerabilities = [
        "CVE-2026-151531; Patched version available under pnpm_11_latest"
        "CVE-2026-151532; Patched version available under pnpm_11_latest"
      ];
    };
    "11_latest" = {
      version = "11.29.1";
      hash = "sha256-gNs8Vqk+kVJo6eD0TPmN9BvoEaABS8Abu5wacy/CEc8=";
    };
    "12" = {
      version = "12.9.0";
      srcHash = "sha256-lcs9nh9GIKfy5QYabUCj/pIpePAjLeeKBlu4UKm8zgM=";
      cargoHash = "sha256-Kyow1HuClzc8qBh1GUUaboOB28ut321hUNVSzctyKEE=";
      patches = [
        (fetchpatch {
          name = "CVE-2026-145650.patch";
          url = "https://github.com/pnpm/pnpm/commit/6bfdae0fbb280b0774e1e8a2cf75932692e81cf8.patch?full_index=1";
          excludes = [
            ".changeset/*"
            "*/tests/*"
            "*/tests.rs"
          ];
          hash = "sha256-1drm6HKIeC83aNS9dJyBTlZA4q3M1zeIGWsJgV2TD0M=";
        })
      ];
      # webpki-root-certs 1.0.10 removes emSign ECC Root CA - G3.
      # rustls-webpki 0.103.16 blocks the revoked eMudhra intermediates.
      cargoPatches = [ ./12-bump-webpki.patch ];
    };
  };

  callPnpmNode =
    variant:
    callPackage ./generic.nix (
      variant
      // {
        #FIXME: remove this hack in a future version.
        nodejs = null; # Passing null to detect out-of-tree overrides
      }
    );

  callPnpmRust = callPackage ./generic-rust.nix;

  callPnpm = variant: if variant ? cargoHash then callPnpmRust variant else callPnpmNode variant;

  mkPnpm = versionSuffix: variant: nameValuePair "pnpm_${versionSuffix}" (callPnpm variant);
in
mapAttrs' mkPnpm variants
