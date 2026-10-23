{
  description = "ricebuddy -- the NixOS buddy rig (sandboxed) for the sunflake agent system";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    rigup.url = "github:YPares/rigup.nix";

    buddybox = {
      url = "github:ineptalchemist/buddybox";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rigup.follows = "rigup";
    };
  };

  outputs =
    inputs:
    let
      rig = inputs.rigup {
        inherit inputs;
        projectUri = "ineptalchemist/ricebuddy";
      };
    in
    rig;
}
