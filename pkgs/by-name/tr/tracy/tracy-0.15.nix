{
  fetchFromGitHub,

  pugixml,
  curl,
  zstd,
  nlohmann_json,
  html-tidy,
  python3,
  pandoc,
}:
{
  version = "0.15.1";
  srcHash = "sha256-r+s66sq6FhxYxrbI5pAAGvNCRqiuo1ZtnDmC+ss9sGQ=";
  patches = [
    ./allow-any-pandoc-version-0.15.1.patch
  ];
  extraNativeBuildInputs = [
    python3
    pandoc
  ];
  extraBuildInputs = [
    pugixml
    curl
    zstd
    nlohmann_json
    html-tidy
  ];
  cpmSrcs = [
    (fetchFromGitHub {
      name = "ImGui";
      owner = "ocornut";
      repo = "imgui";
      rev = "v1.93.1-docking";
      hash = "sha256-+/inTKzb/8y8sEYEuVIU/6o9GtT706WvkADn/TLOfrE=";
    })
    (fetchFromGitHub {
      name = "nfd";
      owner = "btzy";
      repo = "nativefiledialog-extended";
      rev = "v1.4.1";
      fetchSubmodules = true;
      hash = "sha256-zyVosxjbW4lHT/SNFr0PbeY5conpn9hTfZkxn2kxDQE=";
    })
    (fetchFromGitHub {
      name = "md4c";
      owner = "mity";
      repo = "md4c";
      rev = "f9e5eb232b95b737373ae706648cb75bd259ed1a";
      hash = "sha256-I64vYqA55HZv1EiBUmg7fMjXsk9HPtWIXkR4d8Im0hA=";
    })
    (fetchFromGitHub {
      name = "PPQSort";
      owner = "GabTux";
      repo = "PPQSort";
      rev = "v1.0.6";
      hash = "sha256-HgM+p2QGd9C8A8l/VaEB+cLFDrY2HU6mmXyTNh7xd0A=";
    })
    # Transitive from PPQSort
    (fetchFromGitHub {
      name = "PackageProject.cmake";
      owner = "TheLartians";
      repo = "PackageProject.cmake";
      rev = "v1.11.1";
      hash = "sha256-E7WZSYDlss5bidbiWL1uX41Oh6JxBRtfhYsFU19kzIw=";
    })
    (fetchFromGitHub {
      name = "capstone";
      owner = "capstone-engine";
      repo = "capstone";
      rev = "6.0.0-Alpha11";
      hash = "sha256-ShiRgCDhzJB3/t/jeiWWa1IQgj254S7/8MGXjD+TUiM=";
    })
    (fetchFromGitHub {
      name = "base64";
      owner = "aklomp";
      repo = "base64";
      rev = "v0.6.0";
      hash = "sha256-yZhD0QNJbNsx/Zyd6joBenAJJ49Zc2Ry0hZIphbuQr0=";
    })
  ];
}
