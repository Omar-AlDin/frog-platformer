# Audio

The Pixel Adventure pack has no sound. The `.wav` files here are simple retro
sounds made by `tools/make_sounds.gd`:

```powershell
& "<GODOT>" --headless --path . --script res://tools/make_sounds.gd
& "<GODOT>" --headless --path . --import
```

To use your own sounds, replace a file with one of the same name. Each file can
be `.ogg`, `.wav` or `.mp3`; delete the old file if the extension changes. No
code changes are needed.

## Sound effects: `audio/sfx/<name>.<ext>`

| Name          | When it plays                         |
|---------------|---------------------------------------|
| `jump`        | Jump from the ground                  |
| `double_jump` | Jump in the air                       |
| `wall_jump`   | Jump off a wall                       |
| `dash`        | Dash                                  |
| `hit`         | Player dies                           |
| `fruit`       | Fruit collected                       |
| `checkpoint`  | Checkpoint flag raised                |
| `flag`        | Stage cleared                         |
| `bounce`      | Trampoline                            |
| `stomp`       | Enemy defeated by jumping on it       |
| `click`       | Menu button pressed                   |

## Music: `audio/music/<name>.<ext>`

| Name    | Where it plays        |
|---------|-----------------------|
| `menu`  | Main menu             |
| `stage` | Every stage           |

AudioManager restarts the music track when it ends, so no Loop import setting is needed.
