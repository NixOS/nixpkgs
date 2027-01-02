{ lib, ... }:
{
  name = "duckling";
  meta.maintainers = with lib.maintainers; [ charludo ];

  nodes.machine = {
    services.duckling.enable = true;
  };

  testScript = ''
    import json

    machine.wait_for_unit("duckling.service")
    machine.wait_for_open_port(8080)

    machine.succeed("curl --fail http://0.0.0.0:8080/ | grep quack")

    entities = json.loads(machine.succeed(
      "curl --fail http://0.0.0.0:8080/parse"
      " --data-urlencode 'text=tomorrow at eight'"
      " --data 'locale=en_GB' --data 'tz=Europe/Berlin' --data 'dims=[\"time\"]'"
      " --data 'reftime=1798761600000'"
    ))
    assert len(entities) == 1, entities
    assert entities[0]["value"]["value"] == "2027-01-02T08:00:00.000+01:00", entities
  '';
}
