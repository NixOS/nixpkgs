{ python3Packages }:

(python3Packages.toPythonApplication python3Packages.scad-format).overrideAttrs (oldAttrs: {
  meta = oldAttrs.meta // {
    mainProgram = "scad-format";
  };
})
