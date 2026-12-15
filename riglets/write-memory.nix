# Riglet: write-memory -- record a durable finding in a bonsai Trunk.
#
# The form-selection tree, the schema-before-write rule, and the proposal
# semantics of the shared store. The MCP wiring is the `bonsai-mcp` riglet's
# (mcpServers), not this one's: this riglet declares no tools.
self:
{ lib, ... }:
{
  config.riglets.write-memory = {
    meta = {
      description = "Record or update a durable finding (decision, trade-off, why/how, or loose end) in a bonsai Trunk as a fact, belief, or decision. Use for any non-research durable knowledge; for research runs use the research-memory skill instead";
      intent = "playbook";
      disclosure = lib.mkDefault "lazy";
      status = "stable";
      version = "0.1.0";
      keywords = [
        "memory"
        "bonsai"
        "trunk"
        "fact"
        "belief"
      ];
      whenToUse = [
        "recording a durable decision, fix, or finding"
        "the user asks to remember something durable"
        "a non-research finding that belongs in a bonsai Trunk"
      ];
    };

    docs = ./docs/write-memory;
  };
}
