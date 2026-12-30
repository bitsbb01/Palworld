BITSBB01 WORKSHOP v0.7.5 - DEFAULT COMPUTER TERMINAL
Private small update for v0.7.4 on Steam Palworld, UE4SS / PalSchema.
1. Close Palworld and back up saves and your existing Workshop mod.
2. Extract the ZIP into Pal/Binaries/Win64/ue4ss/Mods, overwrite the existing
   Bitsbb01PalVariants files and merge PalSchema. Leave every other module installed.
3. Launch and open a standalone world. The terminal is now selected by default.
   Wait for the Palbox to load and for the runtime mesh to attach.
4. ESC > Bitsbb01 Workshop > Base Terminal: Computer terminal (default) enables all
   verified loaded Palboxes. Original Palbox restores the original geometry and
   saves OFF; selecting the terminal saves ON. No hotkeys required.
5. Build menu: the new matching terminal icon is registered with PalSchema's raw
   DT_BuildObjectIconDataTable, key PalBoxV2, field SoftIcon. This icon stays new
   even if you choose original geometry. To restore the old icon, exit the game
   and remove only PalSchema/mods/Bitsbb01TerminalIcon.
6. If gear stays as question marks, open Pal customization > Pal diagnostics.
   The new read-only scan logs VARIANT GEAR for captured forms and native gear
   IDs. Send the log. The native capture-to-technology unlock gate is NOT fixed
   by this release. No fake captures, free technologies or save-array writes.
 
MESH: Reversed triangle winding only. Source 21,226 vertices, 22,000 triangles;
99.993% area-weighted normal agreement with native winding. Unchanged UV,
normals, tangent attributes, model dimensions and Designer texture.
The visual attachment uses original collision, health, base and interaction.
New 512x512 alpha icon is rendered from the user's supplied terminal.
Automatically attaches as nearby or distant Palboxes stream in; maximum 32
simultaneous verified loaded actors, one creation per three seconds.
Unloaded objects cannot be rendered or replaced until the game loads them.
 
TEST: 20 Lua regression scripts passed including preference persistence,
map cleanup, loaded/distant targeting, original restoration and diagnostic
mapping. The icon ID is confirmed from game data; native table registration,
the in-game mesh appearance and performance still require a local test.
No other feature gates or building pack behavior changed.
 
ROLLBACK: Restore backed-up v0.7.4 main.lua, bbpv_hub_menu.lua,
bbpv_terminal_controller.lua and Terminal/CommandTerminal.bbg.
Remove PalSchema/mods/Bitsbb01TerminalIcon and optional new gear diagnostic
files. No .pak, external mods, external executable or new DLL is required.
All assets are private; model artist retains rights; no permission to redistribute.
