{ lib, ... }:

{
  options = {
    intOption = lib.mkIntOption "An integer option." 42 { };

    intOptionWithExample = lib.mkIntOption "An integer option with example." 0 {
      example = 10;
    };

    strOption = lib.mkStrOption "A string option." "default" { };

    strOptionWithExample = lib.mkStrOption "A string option with example." "foo" {
      example = "bar";
    };

    strListOption = lib.mkStrListOption "A string list option." [
      "a"
      "b"
    ] { };

    strListOptionWithExample = lib.mkStrListOption "A string list option with example." [ ] {
      example = [
        "x"
        "y"
      ];
    };
  };
}
