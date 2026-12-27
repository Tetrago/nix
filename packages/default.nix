{ callPackage }:

{
  onshape = callPackage ./onshape { };
  fullbleed = callPackage ./fullbleed.nix { };
  jupyter-app = callPackage ./jupyter-app { };
  rp = callPackage ./rp.nix { };
  sliver = callPackage ./sliver.nix { };
  vsg = callPackage ./vsg.nix { };
  cine = callPackage ./cine.nix { };
}
