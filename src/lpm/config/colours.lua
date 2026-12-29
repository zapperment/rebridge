-- The colours of the surface's LEDs, which have a red and a green element, each
-- off or at one of three brightnesses; both together give amber. Each colour
-- is 16 x green + red, as the surface takes it (see
-- ../lib/midi/makeColourEvent.lua). The codec uses the lowest and the
-- highest brightness, so that dim and vibrant are easy to tell apart.
return {
  off = 0,
  red = { dim = 1, vibrant = 3 },
  amber = { dim = 17, vibrant = 51 },
  green = { dim = 16, vibrant = 48 },
}
