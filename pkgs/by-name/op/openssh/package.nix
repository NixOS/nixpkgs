import ./generic.nix {
  pname = "openssh";
  version = "10.7p2";
  hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";

  maintainers =
    lib: with lib.maintainers; [
      das_j
      helsinki-Jo
      numinit
      philiptaron
    ];
}
