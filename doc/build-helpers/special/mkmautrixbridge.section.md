# pkgs.mkMautrixBridge {#sec-pkgs-mkMautrixBridge}

`pkgs.mkMautrixBridge` packages a [mautrix](https://github.com/mautrix) Matrix bridge written in Go and built on the bridgev2 framework, such as `mautrix-whatsapp` or `mautrix-signal`.

It wraps [`buildGoModule`](#ssec-language-go) and sets up what these bridges have in common:

- The source is fetched from `github.com/mautrix/<name>` at `tag`, where `<name>` is `pname` without the `mautrix-` prefix.
- End-to-end encryption uses goolm, a pure-Go implementation of the Olm protocol, or libolm when `withGoolm` is false.
- The release tag is embedded in the binary through `-X main.Tag=<tag>`, along with `-s -w`.
- The binary's `--version` output is checked with [`versionCheckHook`](#versioncheckhook).
- `passthru.updateScript` is set to `nix-update-script`.
- `passthru.tests.version` runs [`testers.testVersion`](#tester-testVersion) on the package. It is omitted when `doInstallCheck` is false. Tests set in the package's `passthru.tests` are added to it.
- `meta.homepage`, `meta.changelog` and `meta.mainProgram` are filled in from `pname` and `tag`.

`mkMautrixBridge` supports [fixed-point arguments](#chap-build-helpers-finalAttrs), and accepts all the attributes of `buildGoModule`.
`buildInputs`, `tags`, `ldflags` and `nativeInstallCheckInputs` are appended to the ones above, and `passthru` and `meta` are merged with them, the package's attributes taking precedence.

## Inputs {#sec-pkgs-mkMautrixBridge-inputs}

`pname` (String; _required_)

: The name of the package. It must start with `mautrix-`, and the rest must be the name of the upstream repository.
  It is also used as `meta.mainProgram`.

`tag` (String; _required unless `src` is set_)

: The upstream release tag, for example `"v0.2611.0"`.
  mautrix bridges use calendar versions, so `version` (`"26.11"`) and `tag` are set separately.
  Can be changed with `overrideAttrs`, which also changes the source, the embedded tag and `meta.changelog`.
  Without a tag, no tag is embedded, `meta.changelog` is unset and `doInstallCheck` defaults to false.

`hash` (String; _required unless `src` is set_)

: The hash of the source fetched from GitHub.
  Not passed on to the derivation, so it can't be changed with `overrideAttrs`; override `src` instead.

`withGoolm` (Boolean; _optional_)

: Use goolm, a pure-Go implementation of the Olm protocol, instead of the deprecated libolm.
  To use libolm, set this to false.
  Not passed on to the derivation, so it can't be changed with `overrideAttrs`.
  Packages expose it as an argument instead, so it can be changed with `override`, as shown in [](#ex-pkgs-mkMautrixBridge-libolm).

  _Default value:_ `true`.

## Examples {#sec-pkgs-mkMautrixBridge-examples}

:::{.example #ex-pkgs-mkMautrixBridge}

# Packaging a mautrix bridge

```nix
{
  lib,
  mkMautrixBridge,
  withGoolm ? true,
}:

mkMautrixBridge {
  pname = "mautrix-example";
  version = "26.11";
  tag = "v0.2611.0";
  hash = "...";
  vendorHash = "...";

  inherit withGoolm;

  meta = {
    description = "Matrix-Example puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ ];
  };
}
```

:::

:::{.example #ex-pkgs-mkMautrixBridge-libolm}

# Using libolm instead of goolm

```nix
{ pkgs, ... }:
{
  services.mautrix-whatsapp.package = pkgs.mautrix-whatsapp.override { withGoolm = false; };
}
```

:::
