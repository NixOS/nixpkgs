{ pkgs, ... }:
let
  mainPort = "8080";
in
{
  name = "litellm";

  nodes = {
    machine =
      { ... }:
      {
        # The Uvicorn parent and both workers load the LiteLLM SDK.
        virtualisation.memorySize = 3072;

        services.litellm = {
          enable = true;
          environment = {
            LITELLM_MASTER_KEY = "sk-nixos-test";
            LITELLM_LOCAL_MODEL_COST_MAP = "true";
            NUM_WORKERS = "2";
          };
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("litellm.service")
    machine.wait_until_succeeds(
        "${pkgs.curl}/bin/curl --fail --silent --show-error http://127.0.0.1:${mainPort}/health/liveliness"
    )
  '';

  meta = {
    inherit (pkgs.litellm.meta) maintainers;
  };
}
