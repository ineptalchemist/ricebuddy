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

    # The shared knowledge store's MCP server, wired by the bonsai-mcp riglet.
    bonsai = {
      url = "github:ineptalchemist/BONSAI";
      inputs.nixpkgs.follows = "nixpkgs";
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
