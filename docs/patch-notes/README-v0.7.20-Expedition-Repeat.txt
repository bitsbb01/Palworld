BITSBB01 WORKSHOP — Expedition repeat preview, v0.7.20
Install only after confirming the previous game build loads. Save backup.
Close Palworld and merge the archive contents into
Pal/Binaries/Win64/ue4ss/Mods/ (overwrite only its hub menu script).
Do not install another Expedition Loop provider at the same time.
Workshop > Expeditions > Expedition repeat.
Choose 3x, 5x, 10x or Unlimited (session). 1x disables repeat.
Start a native expedition normally, then collect rewards in the native
expedition box on each completed mission. After observing the native
Reward state and verifying an empty box twice, the controller attempts
to auto-select a team and restart the same native mission.
The final run keeps rewards in the original box. Stop repeating leaves
the currently active mission unchanged. Changes apply without a restart
once installed. Only one manually started station is tracked, single
player only, and a new session begins in 1x mode.
No inventory grants, reward slot changes, timer edits, offline reward
simulation, or automatic hook registration at startup. For safety this
is not an unattended auto-claim implementation. Native automatic team
selection may pick different eligible Pals. Native failures stop the loop.
Offline mock: 3 runs, reward visibility, cancellation, local player
ownership and context changes passed. Cannot verify in-game UE behavior here.
Rollback: restore the original bbpv_hub_menu.lua and remove
bbpv_expedition_loop.lua. No settings or reward files are written.
