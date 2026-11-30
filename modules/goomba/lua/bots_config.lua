-- Bot players: autonomous characters (modules/goomba/cpp/bots.cpp + bots*.lua).
-- Managed by the "sudo goomba bots" command. Ships OFF; no characters are
-- created in the chars table until you turn it on.
-- Fields below: the on/off flag, the roster size, and how many log in at once.
return { enabled = false, roster = 100, online = 50 }
