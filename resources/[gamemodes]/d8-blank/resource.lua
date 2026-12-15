-- d8-blank: Day8 default game mode resource
name 'd8-blank'
version '1.0.0'
author 'Steel Hull Studio'
description 'A bare map: no zombies, animals or traders; your own resources bring the rest'

-- blank is also what a server gets when no resource sets a game mode; ensuring this makes the choice explicit.
-- Frameworks such as Outpost Roleplay build on this. Switch single systems back on from Lua:
--   SetWorldSystem('zombies', true)
gamemode 'blank'
