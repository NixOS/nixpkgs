{
  discord-phoenix,
  commandLineArgs ? [ ],
  ...
}@args:

discord-phoenix.override (
  {
    pname = "discord-phoenix-development";
    channel = "development";
    inherit commandLineArgs;
  }
  // removeAttrs args [ "discord-phoenix" ]
)
