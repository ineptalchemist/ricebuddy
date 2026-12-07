# Riglet: bonsai-mcp, the MCP server for the shared bonsai knowledge store.
#
# Every agent gets the same server pointed at the one shared store under
# /srv/buddy/shared/bonsai: XDG_CONFIG_HOME=/srv/buddy/shared puts the Trunk
# registry at /srv/buddy/shared/bonsai/trunks.json, and BONSAI_AUTHOR=agent
# means all writes are agent-authored and flow through the Trunk's approval
# policy (suggestions by default: writes are proposed, the human approves).
self:
{ pkgs, ... }:
let
  bonsai-mcp = self.inputs.bonsai.packages.${pkgs.stdenv.hostPlatform.system}.bonsai-mcp;
in
{
  config.mcpServers.bonsai.command = pkgs.writeShellApplication {
    name = "bonsai-mcp";
    text = ''
      export XDG_CONFIG_HOME=/srv/buddy/shared
      export BONSAI_AUTHOR=agent
      exec ${bonsai-mcp}/bin/bonsai-mcp "$@"
    '';
  };

  config.riglets.bonsai-mcp.meta = {
    description = "Read and write the shared bonsai knowledge store";
    intent = "base";
    disclosure = "none";
    status = "experimental";
    version = "0.1.0";
  };
}
