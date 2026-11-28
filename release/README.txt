Bledder's First Rooms - BETA v1.19 (EARLY ACCESS)


--->> EASY INSTALL <<---
*Fully close Plutonium before install

1. Extract this whole zip to any folder.


2. Double-click Install.bat. If Windows asks whether to run it, choose Run
   (or More info > Run anyway).

	It copies the zm_bfr mod (with its textures and Look visionset files) into storage\t6\mods, and moves any older BFR_v*.gsc to "BFR old versions" so that the menu doesn't run twice.

	If you had an older version installed, it also takes its textures and Look files out of the game's own folders (the mod has them now), and copies your personal bests, splits and settings into the mod.

	It also turns on Plutonium's scr_allowFileIo setting
  	(in storage\t6\players\plutonium_zm.cfg), which lets the mod save your records,
   	splits, and menu settings so they're kept after you close the game.

	It makes the "BFR Zombies (LAN)" shortcut (see HOW TO PLAY).

	It doesn't ask about ffmpeg any more: the first time you render a clip, the game asks whether to
	download it (see BFR TV).

	It asks whether to set up Discord pings (see DISCORD PINGS). Say no and you can do it any time
	with "Discord pings.bat" in this folder.


3. When it says ALL SET, you're ready to play.





--->> HOW TO PLAY <<---

Two ways, both the same mod:

	ONLINE (normal Plutonium):
		Start Plutonium, launch Black Ops 2 Zombies, open Mods and load "Bledder's First Rooms".

	LAN (optional, without Plutonium's servers):
		Double-click "BFR Zombies (LAN)". Install.bat puts it on your desktop and in this folder.
		It starts the game with the mod already loaded. Friends can join you over LAN or with something
		like ZeroTier. You need to be in a game for them to join, not the main menu.
		It uses your Plutonium name if you've played BFR through Plutonium before. If not, it asks for
		your name the first time.

In the main menu press PLAY: FEATURED has the best rooms and zones (each opens its lobby with the zone picked),
ALL ROOMS has every room (LB / RB or F swaps them). Pick one, then Start Match.
The FEATURED list can change from time to time without an update (the records helper brings the new one).

In a game, the BFR menu opens with your Tactical Grenade button (or type .m in chat).
Always restart from the BFR menu, not the console or a key bind, so your records save and your
Theater films stay good.





--->> KEY BINDS <<---

To open the BFR menu with a different key or controller button, open this file in Notepad:

	%LOCALAPPDATA%\Plutonium\storage\t6\mods\zm_bfr\bfr_keybinds.cfg
	(paste that path into the File Explorer address bar)

	It has the names of every key and controller button (like DPAD_DOWN or BUTTON_BACK). Put one between
	the quotes, save it, and go back to the main menu. Installing a new version keeps your changes.





--->> MANUAL INSTALL <<---
*Fully close Plutonium before install

Copy the zm_bfr folder from "BFR files" into  %LOCALAPPDATA%\Plutonium\storage\t6\mods
(paste that path into the File Explorer address bar), and bfr_keybinds.cfg into that zm_bfr folder,
remove any older BFR_v*.gsc from storage\t6\scripts\zm, then load the mod from Plutonium's Mods menu.

	If you want to keep records, splits and settings preserved even after closing the game, you will need to open the file:

		storage\t6\players\plutonium_zm.cfg

	...and add this line to it:

		seta scr_allowFileIo "1"





--->> UNINSTALL <<---

Close Plutonium, then double-click Uninstall.bat (in the "BFR files" folder).

	It removes the zm_bfr mod, the records helper (stopped, and no longer started with Windows), the "BFR Leaderboards" and "BFR Zombies (LAN)" shortcuts on your desktop, ffmpeg if BFR downloaded it, and anything left from an older version (every BFR_v*.gsc, "BFR old versions", and its textures and Look files). Your clips and videos in storage\t6\BFR clips stay.

	It asks before deleting your personal bests, splits and menu settings (mods\zm_bfr\scriptdata). The scr_allowFileIo setting is left on.





WORLD RECORDS
At game over the mod sends
your run to the records sheet if every setting was the room's default all game, and shows the world record for the room, zone and player count.

A run has to get past the round it started on to count: past round 10, or past round 15 for 3 and 4 players (they start on 15 in every room but the Shaft).

To see every world record, double-click "BFR Leaderboards" in this folder (Install.bat puts it on your desktop too). It opens the records page in your browser.
In a game, the scoreboard (Tab) shows the room's world records under it (kept up to date by the records helper).
In the main menu, Leaderboards has every map's records, and a PLAYERS tab after the maps: the top 10 players by world records held, with how many are 1P, 2P, 3P and 4P records and each one's highest round, then the highest round of all. X / Square (P on the keyboard, or a click) shows ALL or one player count. A co-op record counts for each of its players.
Pick any record for its RECORD INFO: the TOP 5 runs for that room, zone and player count (each team's best run, so one player can't fill the list), your own run lit up, or where you are if you're not in the top 5, and WATCH when the record has a film.
Or copy and paste this link into your browser (it works on your phone too):

	https://script.google.com/macros/s/AKfycbw13-FkHmbY6iU6sDReNgqvUWrh_cK68jHlwQuzk-E7NcP3XA-Y57Ff1b6crH-xD5KT0w/exec

The game can't reach the internet itself, so a small helper does it:

Install.bat puts BFR_records_helper.ps1 in storage\t6\BFR records helper, starts it, and sets it to start with Windows.

It sleeps until Black Ops 2 is open, then only watches the files the mod writes in

	(mods\zm_bfr\scriptdata\firstrooms)

...and sends your run to the sheet. Without it running the mod works the same, "Records are offline" shows at the top of the screen, and your run is sent the next time the helper runs.

Install.bat tells you if the helper didn't start (an antivirus can stop it).

To stop it starting with Windows, delete "BFR records helper" from your Startup folder:

	(Win+R, shell:startup).

When your run is the world record, the helper also keeps a copy of that game's Theater demo in storage\t6\BFR record demos, so it isn't lost when the game clears old demos, and sends that demo to the records sheet. The demo is the record's proof, and anyone can watch it from the main menu's Leaderboards. A demo holds the game and your player name, nothing else. Nothing else is uploaded.

The helper also downloads the other records' demos into storage\t6\demos (their names start with bfr_wr_), so you can watch them from the Leaderboards.

Your own best game in each room is kept in storage\t6\BFR record demos too, for My Records (on the Leaderboards page). Uninstall.bat leaves that folder alone.




BFR TV (CLIPS)
In Theater, play a film and press Record (R) to start a clip and again to stop it. In the Keep Clip box pick Save Clip: the clip is saved as a short film of its own, named after its room (rename it later in BFR TV).

Keep two or more clips in a film, then Esc > Save Montage joins them into one film that cuts from clip to clip. Edit Montage (the game's own editor) previews, reorders, fades or deletes them first. Montages are in BFR TV too. A montage of a world record's film can go on that record (POST TO RECORD), and the Leaderboards then show WATCH MONTAGE.

In the main menu, BFR TV has two pages (and CLIPS / MONTAGES on each, Tab or Back to switch):
	MY CLIPS		your clips. Pick one to watch it, render it, post it to Community, rename it or delete it.
				Y (S on the keyboard, or a click on it) groups them: by game (the film each came from)
				or by room, or not grouped.
	COMMUNITY		every clip players have posted. Pick one to watch it (it downloads first), like it or render it.
				Y (S on the keyboard) sorts it newest or most liked first. The most liked clip of the
				last week is pinned at the top as the Clip of the Week.
NEW shows next to COMMUNITY when someone has posted a clip or montage since you last looked there, and on
those posts while you look.

Names (RENAME) can be up to 40 letters long.

Watching a clip or a montage plays it with no Theater controls. Esc gives Restart, each clip of a montage to skip to, and Leave (back to BFR TV). At the end it stops and offers Restart.

BFR's own HUD (timers, splits and the rest, the BFR menu, game over lines) isn't drawn in Theater, so
it's not in clips, montages or renders: only the game's HUD and the name of the player you're watching.
(This is for games played from BETA v1.17 on; older films still show it.)

RENDER VIDEO makes a smooth video of a clip, at 60 or 30 FPS, with the game's HUD but without
Theater's controls, and no sound. The clip plays slowly while it renders (about 8 seconds per second
of clip at 60 FPS): leave the game in front until it says Rendered. The video is saved in
storage\t6\BFR clips\videos: OPEN VIDEOS FOLDER at the top of My Clips (or V, or X / Square on a
controller) opens it. MP4 videos are made with ffmpeg (a free video tool, about 110 MB, from gyan.dev):
the first time you render without it, the game asks whether to download it (the records helper gets
it). Say Not Now and videos are bigger AVI files; pick MP4 again later and it asks again.
Your own screenshots are moved out of the way while it renders and put back after.

Whenever a film plays, the name of the player you're watching shows small at the top, so it's in
every rendered video and screen recording: a clip can't be passed off as someone else's.

RECORD TAKEN
When someone beats one of your world records, the main menu shows it in a strip along the bottom for a
week: who took it, where, and their round. Take the record back and its note goes.

DISCORD PINGS
Get a ping on Discord when someone beats one of your world records, solo or co-op. In co-op, each
player who lost the record and has set this up gets pinged.

	1. Join the BFR Discord server (the ping can only reach its members):

		https://discord.gg/bCK2c2c6kH

	2. Double-click "Discord pings.bat" in this folder (Install.bat offers it too).
	3. In Discord: User Settings (the cog) > Advanced > turn on Developer Mode. Then right-click your
	   own name > Copy User ID, and paste it into the window.
	4. Open Black Ops 2 to the BFR main menu once, with the records helper running: it links your game
	   name to your Discord.

To stop the pings, run "Discord pings.bat" again and type off.

The records helper does the saving and posting: your clips and montages are kept in storage\t6\BFR clips. A posted clip's film goes to the records sheet, like a record's demo. Keep the helper running (Install.bat starts it with Windows): without it, clips don't save and Community says it can't get the clips.




UPDATES
When a new version of BFR is out, the update popup opens as soon as the main menu does (once each time you
start the game), and UPDATE NOW shows above PLAY (the records helper looks on GitHub when it starts, each
time the game opens, and every few hours while it's open). UPDATE NOW downloads it in a few seconds. Then
RESTART NOW: the game closes, the update goes in, and the game starts again by itself. (Not now? Press Esc.
Once it's downloaded, it also goes in by itself whenever you next close Black Ops 2.) Only the mod and the helper change; your records, settings
and key binds stay. UPDATES in the main menu checks again any time. Without the records helper running
there are no update checks: download the new zip and run Install.bat as before.




ABOUT THE TEXTURES
They're part of the mod, so they only change the game while the mod is loaded:
  ~-gp_glo_corrugated_metal_holes_c.iwi          TranZit Garage window sheet, see-through
  ~-grus_window_glass_wired_c.iwi                TranZit Garage glass, lighter
  ~-gglobal_window_glass_reinforced_c.iwi        TranZit Garage glass, lighter
  ~-gglobal_window_glass_c.iwi                   window glass, lighter
  loadscreen_transit_classic.iwi                 TranZit's loading screen shows the Diner
  ~sprites_flare_mp_red-r&sprit~a14528f4.iwi     Nuketown's sun flare removed




CHARACTER
Switched off in v1.19: Graphics > Character isn't in the menu, and everyone plays as the map's own
characters. (Players felt zombies hit harder after switching outfits, so it's off while we look into it.)
When it comes back: in a game, Graphics > Character picks your own player model on every map: CIA (the suit) or CDC (the
hazmat suit), arms and all. Default is the map's own (Nuketown and the Farm: players 1 and 3 CIA, 2 and 4
CDC; the other maps: their four characters). The models come with the mod.
Custom outfits: your own CIA / CDC textures in storage\t6\images still show, on every map. BFR only puts
the game's own textures there where you don't have a file of that name (and Uninstall.bat takes out only
those, if they're unchanged).




ABOUT THE LOOK
The host's Graphics > Look (Default, Neutral, Night) uses these files, which are part of the mod:
  bfr_clean.vision
  bfr_clean_b.vision
  bfr_clean_candy.vision
  bfr_clean_candy_b.vision
  bfr_clean_church.vision
  bfr_clean_church_b.vision
  bfr_clean_corridor.vision
  bfr_clean_corridor_b.vision
  bfr_clean_diner.vision
  bfr_clean_diner_b.vision
  bfr_clean_highrise.vision
  bfr_clean_highrise_b.vision
  bfr_clean_nuked.vision
  bfr_clean_nuked_b.vision
  bfr_clean_prison.vision
  bfr_clean_prison_b.vision
  bfr_clean_topbarn.vision
  bfr_clean_topbarn_b.vision
  bfr_clean_transit.vision
  bfr_clean_transit_b.vision
  bfr_night.vision
  bfr_night_b.vision
  bfr_night_diner.vision
  bfr_night_diner_b.vision
  bfr_night_highrise.vision
  bfr_night_highrise_b.vision
*Everyone in the game needs the mod for the look to show.
