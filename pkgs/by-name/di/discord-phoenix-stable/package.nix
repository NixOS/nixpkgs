{
  discord-phoenix,
  commandLineArgs ? [ ],
  ...
}@args:

discord-phoenix.override (
  {
    pname = "discord-phoenix-stable";
    channel = "stable";
    inherit commandLineArgs;
  }
  // removeAttrs args [ "discord-phoenix" ]
)
