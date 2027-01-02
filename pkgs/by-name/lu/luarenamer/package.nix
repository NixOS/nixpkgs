# SPDX-FileCopyrightText: 2025-2026 Hana Kretzer <hanakretzer@nanoyaki.space>
#
# SPDX-License-Identifier: MIT
{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnet-sdk_10,
  dotnet-aspnetcore_10,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "luarenamer";
  version = "6.4.4+abstr.6.0.1";

  src = fetchFromGitHub {
    owner = "Mik1ll";
    repo = "LuaRenamer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-F0m3lAy4hcyXwQipYgrPPdNU8KlkCZLKzKLahstiiTs=";
  };

  dotnet-sdk = dotnet-sdk_10;
  dotnet-runtime = dotnet-aspnetcore_10;

  nugetDeps = ./deps.json;
  projectFile = "LuaRenamer/LuaRenamer.csproj";

  # The tag ends in the version of Shoko.Abstractions it was built for. Without
  # this, Shoko reads that as part of the version and sees a development build.
  preBuild = ''
    versionForDotnet=${lib.head (lib.splitString "+" finalAttrs.version)}
  '';

  executables = [ ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      ''v([0-9]+\.[0-9]+\.[0-9]+\+abstr\.[0-9]+\.[0-9]+\.[0-9]+)$''
    ];
  };

  meta = {
    homepage = "https://github.com/Mik1ll/LuaRenamer";
    changelog = "https://github.com/Mik1ll/LuaRenamer/releases/tag/${finalAttrs.src.tag}";
    description = "Plugin for Shoko that allows users to rename their collection using Lua";
    license = [
      lib.licenses.gpl3
      lib.licenses.lgpl3
    ];
    maintainers = with lib.maintainers; [ nanoyaki ];
    inherit (dotnet-sdk_10.meta) platforms;
  };
})
