# Tmpfiles {#module-boot-tmpfiles-backends}

The option

```
boot.tmpfiles.<name>.enable = true;
```

controls the used backend for tmpfile generation. This makes it possible to plug in and operate custom temporary file generators.

## Examples {#module-boot-tmpfiles-backends-examples}

```nix
{
  boot.tmpfiles.seedfiles.enable = true;
}
```

As a result, the generation of temporary files would be handled by seed files.
