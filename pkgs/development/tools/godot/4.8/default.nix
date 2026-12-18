{
  version = "4.8-stable";
  hash = "sha256-viywZNaJI+e6zjv4sKsLZXt7EL8oABRjkWLS3yJMt6I=";
  default = {
    exportTemplatesHash = "sha256-uEacCT4l+rO3jI4+EkdM2WJVARa6Nj6se7g63JxzDHg=";
  };
  mono = {
    exportTemplatesHash = "sha256-8sdgUU9GXZY71QohPj8TyOrB3SJc0u0ZhfhU6A/3nP0=";
    nugetDeps = ./deps.json;
  };
}
