# Nixpkgs Library Functions {#sec-functions-library}
[]{#id-1.4} <!-- legacy anchor -->

Nixpkgs provides a standard library at `pkgs.lib`, or through `import <nixpkgs/lib>`.

## Using `pkgs.lib`:

------------------------------------> any knowledge that is needed to use this method? help wanted :)

```nix
{pkgs, ...}: let
  foo = pkgs.lib.isString "bar";
in
  builtins.trace foo foo
```

## Using `import <nixpkgs/lib>`:

```nix
let
  lib = import <nixpkgs/lib>;
  foo = lib.isString "bar";
in
  builtins.trace foo foo
```
