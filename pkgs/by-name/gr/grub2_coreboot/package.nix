{
  grub2,
  ...
}@args:

grub2.override (
  {
    corebootSupport = true;
  }
  // removeAttrs args [ "grub2" ]
)
