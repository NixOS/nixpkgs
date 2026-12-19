{ lib }:

{
  tlsRecommendationsOption = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.enum [
        "modern"
        "intermediate"
      ]
    );
    default = null;
    example = "intermediate";
    description = ''
      By default, H2O, without prejudice, will use as many TLS versions &
      cipher suites as it & the TLS library (OpenSSL) can support. The user is
      expected to hone settings for the security of their server. Setting some
      constraints is recommended, & if unsure about what TLS settings to use,
      this option gives curated TLS settings recommendations from TLSRefs’s
      ‘TLS Configurator’ project (see <https://configurator.tlsref.org>) or
      read TLSRefs TLS guidelines (see <https://docs.tlsref.org>).

      modern
      : Modern clients that support TLS 1.3, with no need for backwards
        compatibility

      intermediate
      : Recommended configuration for a general-purpose server

      The default for all virtual hosts can be set with
      {option}`services.h2o.defaultTLSRecommendations`, but this value can be
      overridden on a per-host basis using
      {option}`services.h2o.hosts.<name>.tls.recommmendations`. The settings
      will also be overidden by manual values set with
      {option}`services.settings.h2o.hosts.<name>.tls.extraSettings`.

      NOTE: older/weaker ciphers might require overriding the OpenSSL version
      of H2O (such as `openssl_3_5`). This can be done with
      {option}`sevices.settings.h2o.package`.
    '';
  };
}
