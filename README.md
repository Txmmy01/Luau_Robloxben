# Luau Robloxben – Floating Throw Island

## Map generator

The repository was empty, so this project now includes a procedural Roblox map generator.

### Install in Roblox Studio

1. Open the place in Roblox Studio.
2. In **Explorer**, open **ServerScriptService**.
3. Insert a **Script** named `FloatingThrowIsland.server.lua`.
4. Copy the complete contents of `Studio/FloatingThrowIsland.server.lua` into that Script.
5. Press **Play**. The map is generated under `Workspace/FloatingThrowIsland`.

The generator builds the floating checkerboard island, blocky dirt cliffs, four fenced player plots with spawn points, the orange WERFEN line, the receding green runway, leaderboards, striped shops, mystery relic, treasure chest, trees, plants, stones, training weights, lighting and the top-screen instruction banner.

Running the script again replaces only the generated `Workspace/FloatingThrowIsland` model.

### Notes

- The map is created from anchored Roblox Parts and Models at runtime.
- Shop, relic and chest prompts currently show a short placeholder notification; connect them to your game economy/inventory when those systems exist.
- The request contained a visual description, but no reference image attachment was available to inspect. Styling and layout are based on the written specification.
