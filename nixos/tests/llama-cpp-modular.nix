{ lib, ... }:
{
  _class = "nixosTest";

  name = "llama-cpp-modular";
  meta.maintainers = with lib.maintainers; [ randomizedcoder ];

  nodes.machine =
    { pkgs, ... }:
    let
      instance = settings: {
        imports = [ pkgs.llama-cpp.services.default ];
        llama-cpp.settings = {
          model = pkgs.fetchurl {
            url = "https://huggingface.co/ggml-org/models-moved/resolve/499bc8821c6b12b4e53c5bffcb21ec206f212d81/tinyllamas/stories260K.gguf";
            hash = "sha256-Jwy6G9UQn0LQM1D2BAYCRWBGTbFzwOOH2R8EJtO9JW0=";
          };
          threads = 1;
        }
        // settings;
      };
    in
    {
      system.services = {
        llama-one = instance {
          port = 8081;
          alias = "model-one";
          temp = 0.25;
        };
        llama-two = instance {
          port = 8082;
          alias = "model-two";
          temp = 0.75;
        };
      };
    };

  testScript = ''
    import json

    instances = [
        ("llama-one", 8081, "model-one", 0.25),
        ("llama-two", 8082, "model-two", 0.75),
    ]


    def get(port: int, path: str, args: str = ""):
        return json.loads(
            machine.succeed(f"curl --fail --silent {args} http://localhost:{port}{path}")
        )


    def complete(port: int) -> int:
        body = json.dumps({"prompt": "Once upon a time", "n_predict": 8})
        return get(port, "/completion", f"--json '{body}'")["tokens_predicted"]


    for unit, port, alias, temp in instances:
        machine.wait_for_unit(unit)
        machine.wait_until_succeeds(f"curl --fail http://localhost:{port}/health")

        with subtest(f"{unit} uses its own settings"):
            t.assertEqual(get(port, "/v1/models")["data"][0]["id"], alias)
            params = get(port, "/props")["default_generation_settings"]["params"]
            t.assertAlmostEqual(params["temperature"], temp)

        with subtest(f"{unit} has its own state and cache"):
            pid = machine.succeed(f"systemctl show --property MainPID --value {unit}").strip()
            environ = machine.succeed(f"tr '\\0' '\\n' < /proc/{pid}/environ").splitlines()
            t.assertIn(f"STATE_DIRECTORY=/var/lib/{unit}", environ)
            t.assertIn(f"LLAMA_CACHE=/var/cache/{unit}", environ)

        with subtest(f"{unit} generates text"):
            t.assertEqual(complete(port), 8)

    with subtest("one instance keeps running when the other stops"):
        machine.systemctl("stop llama-one")
        machine.wait_for_closed_port(8081)
        t.assertEqual(complete(8082), 8)
  '';
}
