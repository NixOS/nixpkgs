# A consumer sends its full contract options to `want`, and `mkContract` sets the default of each `result` from `results`.
# Thus the user sets only the `request`.
{
  config,
  lib,
  options,
  ...
}:

let
  inherit (lib) mkOption types;
  inherit (config.contracts) number;

  consumerOption =
    name:
    mkOption {
      type = types.nullOr (
        types.either types.path (
          number.mkContract [ "app" name ] {
            request.value.default = 42;
          }
        )
      );
      default = null;
    };
in
{
  imports = [ lib.contract.module ];

  options = {
    meta = mkOption {
      type = types.attrs;
      default = { };
    };

    consumer = lib.genAttrs [
      "routed"
      "partial"
      "manual"
      "unrouted"
      "noProvider"
      "path"
      "unset"
    ] consumerOption;

    increment = mkOption {
      type = number.mkProviderType {
        fulfill = request: { value = request.value + 1; };
      };
      default = number.providerRequests.increment;
    };

    # The path given to `mkContract` is not the path in `want`.
    mismatched = mkOption {
      type = number.mkContract [ "app" "elsewhere" ] { };
      default = { };
    };

    # A `result` field that sets `default` replaces the default from `results`.
    overridden = mkOption {
      type = number.mkContract [ "app" "routed" ] {
        result.value.default = 7;
      };
      default = { };
    };
  };

  config = {
    contractDefinitions.number = {
      meta = {
        description = "A number.";
        maintainers = [ ];
      };
      interface = {
        request.value = mkOption {
          description = "Input value.";
          type = types.int;
        };
        result.value = mkOption {
          description = "Output value.";
          type = types.int;
        };
      };
    };

    consumer = {
      routed.request.value = 5;
      partial = { };
      manual = {
        request.value = 1;
        result.value = 100;
      };
      unrouted = {
        request.value = 1;
        result.value = 100;
      };
      noProvider.request.value = 1;
      path = "/some/path";
    };

    contracts.number = {
      want.app = lib.mapAttrs (_: v: lib.mkIf (lib.contract.isInstance v) v) config.consumer;
      providers.increment = {
        module = options.increment;
        contract = [ ];
      };
      instances = lib.mkIf (number.defaultProvider == null) {
        app = {
          routed = number.providers.increment;
          partial = number.providers.increment;
          manual = number.providers.increment;
        };
      };
    };
  };
}
