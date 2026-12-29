import ./generic.nix {
  pname = "openssh";
  version = "10.7p2";
  hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";

  extraPassthru = pkgs: {
    updateScript = pkgs.directoryListingUpdater {
      pname = "openssh";
      url = "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/";
      extraRegex = "[\\d.]+p\\d+"; # Skip openssh-*-vs-openbsd.diff.gz
    };
  };

  maintainers =
    lib: with lib.maintainers; [
      das_j
      helsinki-Jo
      numinit
      philiptaron
    ];
}
