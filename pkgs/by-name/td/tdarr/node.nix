{ mkTdarr, ccextractor }:

mkTdarr {
  pname = "tdarr-node";
  component = "node";

  hashes = {
    linux_x64 = "sha256-Eu3bagwPkHQVdOUXtIpbSh91sMb0ClTWcFIGy7XA3Uk=";
    linux_arm64 = "sha256-ChK16ATFKtvlRomDGxan3SA6vTwjCfDo7Yey61jQiM4=";
    darwin_arm64 = "sha256-v8kWURmSjRnwZlF7ugInEjc5kc8UiRbw5tsUh0+aUQk=";
  };

  includeInPath = [ ccextractor ];
}
