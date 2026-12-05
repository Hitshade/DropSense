# Artwork source

Everything in `addon/DropSense/Media` except `Fonts/` is drawn from code by `python -m tools.art.make_art`
(original art, no game assets): the icon, the options banner, the sidebar icons and the small UI textures.

- `DropSenseIcon-preview.png`: the 256 px addon and minimap icon.
- `DropSenseBanner-preview.png`: the options window banner (shown at about half size in game).

The banner wordmark is rendered with Caladea Bold (Apache-2.0) at build time; no font file for it ships.
The options window text uses Inter (SIL Open Font License 1.1), shipped in `Media/Fonts`.
