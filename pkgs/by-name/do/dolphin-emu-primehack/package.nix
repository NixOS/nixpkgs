{
  dolphin-emu,
  ...
}@args:

dolphin-emu.override (
  {
    dolphinVariant = "primehack";
  }
  // removeAttrs args [ "dolphin-emu" ]
)
