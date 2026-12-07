# Official Blender Lab MCP server: stdio MCP that drives the Blender "MCP" extension
# listening on localhost:9876.
{
  lib,
  fetchgit,
  python3Packages,
}:
python3Packages.buildPythonApplication rec {
  pname = "blender-mcp";
  version = "1.0.2-unstable-dbbf836";
  pyproject = true;

  src = fetchgit {
    url = "https://projects.blender.org/lab/blender_mcp.git";
    rev = "dbbf836ad4b1025f14a2b3b504c43903f39e0b04";
    hash = "sha256-7+v0AzVpDvDqddnDdCObQRirUpo6gF6aMiUFCsyrW3E=";
  };
  sourceRoot = "${src.name}/mcp";

  build-system = [ python3Packages.setuptools ];

  # Pinned to mcp < 2: it uses the 1.x `mcp.server.fastmcp` API.
  dependencies =
    with python3Packages;
    [
      mcp_1
      pyyaml
      docutils
    ]
    ++ mcp_1.optional-dependencies.cli;

  pythonImportsCheck = [ "blmcp" ];

  meta = {
    description = "MCP server for Blender (Blender Lab)";
    homepage = "https://projects.blender.org/lab/blender_mcp";
    license = lib.licenses.gpl3Plus;
    mainProgram = "blender-mcp";
  };
}
