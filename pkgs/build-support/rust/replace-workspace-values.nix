{
  writers,
  python3Packages,
}:
writers.writePython3Bin "replace-workspace-values" {
  libraries = with python3Packages; [
    tomli
    tomli-w
  ];
  flakeIgnore = [
    "E501"
    "W503"
  ];
} (builtins.readFile ./replace-workspace-values.py)
