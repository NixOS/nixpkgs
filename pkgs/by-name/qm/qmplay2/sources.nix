{ fetchFromGitHub }:

{
  qmplay2 =
    let
      self = {
        pname = "qmplay2";
        version = "26.12.21";

        src = fetchFromGitHub {
          owner = "zaps166";
          repo = "QMPlay2";
          tag = self.version;
          hash = "sha256-yid5YijRVVN74R9uUg8ORdZYK/+hSn7UL+Fs69w1axk=";
        };
      };
    in
    self;

  qmvk = {
    pname = "qmvk";
    version = "0-unstable-2026-11-25";

    src = fetchFromGitHub {
      owner = "zaps166";
      repo = "QmVk";
      rev = "2869bea693bd6351c2166bdb17a8e648ab1395d5";
      hash = "sha256-LXxwL0jDpV5V/pSf+5NiqG5tTj9/kmN4HW8IZjsVm2E=";
    };
  };
}
