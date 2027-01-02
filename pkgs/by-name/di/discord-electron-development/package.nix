{
  discord-electron,
  ...
}@args:

discord-electron.override (
  { pname = "discord-development"; } // removeAttrs args [ "discord-electron" ]
)
