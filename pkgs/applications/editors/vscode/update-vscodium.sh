#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash nix curl coreutils jq common-updater-scripts prefetch-npm-deps

set -eou pipefail

latestVersion=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} -sL https://api.github.com/repos/VSCodium/vscodium/releases/latest | jq -r ".tag_name")
currentVersion=$(nix-instantiate --eval -E "with import ./. {}; vscodium.version or (lib.getVersion vscodium)" | tr -d '"')
latestUpstream=$(curl -sL "https://raw.githubusercontent.com/VSCodium/vscodium/refs/tags/$latestVersion/upstream/stable.json" | jq -r ".tag")

echo "latest  version: $latestVersion"
echo "current version: $currentVersion"
echo "latest upstream version: $latestUpstream"

if [[ "$latestVersion" == "$currentVersion" ]]; then
    echo "package is up-to-date"
    exit 0
fi

for i in \
    "x86_64-linux linux-x64 tar.gz" \
    "aarch64-linux linux-arm64 tar.gz" \
    "loongarch64-linux linux-loong64 tar.gz" \
    "riscv64-linux linux-riscv64 tar.gz" \
    "aarch64-darwin darwin-arm64 zip"; do
    set -- $i
    hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri $(nix-prefetch-url "https://github.com/VSCodium/vscodium/releases/download/$latestVersion/VSCodium-$2-$latestVersion.$3"))
    update-source-version vscodium $latestVersion $hash --system=$1 --ignore-same-version
done

update-source-version vscodium $latestUpstream --version-key=vscodeVersion --ignore-same-version --ignore-same-hash

# Copilot uses proposed APIs from the VS Code release underlying VSCodium.
copilotAttr=vscode-extensions.github.copilot-chat_vscodium
copilotSource=$(nix --extra-experimental-features nix-command store prefetch-file \
    --json --unpack --name source \
    "https://github.com/microsoft/vscode/archive/refs/tags/$latestUpstream.tar.gz")
copilotSourcePath=$(jq -r '.storePath' <<< "$copilotSource")
copilotSourceHash=$(jq -r '.hash' <<< "$copilotSource")
copilotVersion=$(jq -er '.version' "$copilotSourcePath/extensions/copilot/package.json")
copilotNpmDepsHash=$(prefetch-npm-deps "$copilotSourcePath/extensions/copilot/package-lock.json")

NIXPKGS_ALLOW_UNFREE=1 update-source-version "$copilotAttr" "$copilotVersion" "$copilotSourceHash" \
    --source-key=vscodeSrc --ignore-same-version --ignore-same-hash
NIXPKGS_ALLOW_UNFREE=1 update-source-version "$copilotAttr" "$copilotVersion" "$copilotNpmDepsHash" \
    --source-key=src.npmDeps --ignore-same-version --ignore-same-hash
