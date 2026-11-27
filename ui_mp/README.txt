t6\zombie\hudperkszombie.lua is the game's own compiled file with one float changed: Buried's perk row
CoD.Perks.TopStart, -180, to the other maps' -140. Don't replace it with the decompiled copy in
ui_dump_original: that lost code and fills the whole row with icons. To remake it, swap the bytes of
-180.0 (little-endian float, one match) in the stock file for those of -140.0.

t6\hud\ingamemenus.lua is the game's in-match menu base (decompiled: it is short and came out whole), with the D-pad's plain binds put back while the pause menu is open (CoD.InGameMenu.BFRDpad).
