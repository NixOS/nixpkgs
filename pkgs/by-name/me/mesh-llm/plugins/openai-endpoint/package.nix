{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  buildPackages,
  pkg-config,
  openssl,
  nix-update-script,
  mesh-llm,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mesh-llm-openai-endpoint-plugin";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "Mesh-LLM";
    repo = "openai-endpoint-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gPeMvX6VyapdGu+QhzgRIIkOdcbQ40vCaWd9NqDvQCE=";
  };

  cargoHash = "sha256-ZLKTLn1mPqNP9WN2ylw18baXjSzPO5bW7h889bSBC+o=";

  __structuredAttrs = true;

  env.PROTOC = lib.getExe' buildPackages.protobuf "protoc";

  # Only the tests' HTTP client (reqwest) needs OpenSSL; macOS uses its own TLS.
  nativeCheckInputs = lib.optionals (!stdenv.hostPlatform.isDarwin) [ pkg-config ];
  checkInputs = lib.optionals (!stdenv.hostPlatform.isDarwin) [ openssl ];

  passthru = {
    # The name the plugin reports to the host, which must match its [[plugin]] entry.
    pluginName = "openai-endpoint";
    updateScript = nix-update-script { };
    # Without a server URL the plugin has nothing to attach and the test node has no server.
    testSettings.settings.url = "http://127.0.0.1:8000/v1";
    tests.starts = mesh-llm.tests.plugins;
  };

  meta = {
    description = "Attach an OpenAI-compatible server to a MeshLLM mesh";
    homepage = "https://github.com/Mesh-LLM/openai-endpoint-plugin";
    changelog = "https://github.com/Mesh-LLM/openai-endpoint-plugin/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kleinbem ];
    mainProgram = "openai-endpoint";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
