{
  lib,
  stdenv,
  stdenvNoCC,
  autoPatchelfHook,
  alsa-lib,
  testers,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension (finalAttrs: {
  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    (lib.getLib stdenv.cc.cc)
    alsa-lib
  ];

  mktplcRef =
    let
      sources = {
        "x86_64-linux" = {
          arch = "linux-x64";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          hash = "sha256-MTxILmQuMcPj+bme4nQEaOwH08WgA12ziQDoolOyjcM=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-RoPXZ2ojR1lapVBlwmTjRjgCgqn1SYanBeKZaXMkT3o=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-qKHOJpcF29UC8og7NoAeg5vOsQ+LKStZUAbLWnxUwzc=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
          hash = "sha256-bLMAflxCbOZ2ekxxMfFb1PIGfAdO7noQTu9RGx7FnU4=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-XVL+8ekp3/Ip1OUoAOtVLflcLA1I+qK/t/A4UhCx9p0=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-ZCVTAI2YMvjJd/u8vI5mX6D7D7Q0m+aRyJusUPu805Y=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
          hash = "sha256-MTxILmQuMcPj+bme4nQEaOwH08WgA12ziQDoolOyjcM=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-RoPXZ2ojR1lapVBlwmTjRjgCgqn1SYanBeKZaXMkT3o=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-qKHOJpcF29UC8og7NoAeg5vOsQ+LKStZUAbLWnxUwzc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        };
      };
    in
    {
      name = "claude-code";
      publisher = "anthropic";
<<<<<<< HEAD
<<<<<<< HEAD
      version = "2.1.337";
=======
<<<<<<< HEAD
      version = "2.1.337";
=======
      version = "2.1.347";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      version = "2.1.347";
=======
      version = "2.1.337";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    }
    // sources.${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported system ${stdenvNoCC.hostPlatform.system}");

  passthru.tests.bundled-claude-runs = testers.testVersion {
    package = finalAttrs.finalPackage;
    command = "${finalAttrs.finalPackage}/share/vscode/extensions/anthropic.claude-code/resources/native-binary/claude --version";
  };

  meta = {
    description = "Harness the power of Claude Code without leaving your IDE";
    homepage = "https://docs.anthropic.com/s/claude-code";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=anthropic.claude-code";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ xiaoxiangmoe ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
