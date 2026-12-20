# Mario Kart DS HD Lua HUD

Use [hud_hd.lua](hud_hd.lua) to record a time trial with sharp controls, boost and PRB indicators, speed, Mushroom count, lap number, race timer and animated results. The shapes and numbers are drawn at the output resolution. You can use the same layout for a 720p preview and a 4K recording.

You need a build of [DeSmuME WiDeScreen](https://github.com/foxxmkds/desmume-widescreen) with **`gui.hd` version 1**. The emulator's `LUA_HUD.md` describes the API and build options. During development use the `feature/resolution-independent-lua-hud` branch. If you have an older Windows build or need the bitmap editor, use [hud_script.lua](hud_script.lua) instead. Run one entry point at a time.

## Record on Windows

1. Keep the `scripts` folder next to `hud_hd.lua`. Open your copy of Mario Kart DS in DeSmuME WiDeScreen.
2. Select the GPU resolution before recording. WiDeScreen uses a 640×360 base per screen. Choose **3× for 1920×1080** or **6× for 3840×2160**. Resizing the window alone leaves the capture resolution unchanged.
3. Load `hud_hd.lua` in the Lua console. Enter a time trial. During a race, check that the D-pad responds and there is only one timer.
4. Use AVI recording and disable recording the bottom screen for a 16:9 video. Try a short recording first to check the codec, colors and audio. For both screens at 6× the frame is 3840×4320.

## Record on Linux

Build the GTK3 frontend with `-Dlua-hud=true`, Lua 5.4 or 5.3 development files and libagg. Install the x264 executable for recording. From this HUD directory, start the emulator with the absolute path to the script.

```sh
DESMUME_LUA_HUD="$PWD/hud_hd.lua" /path/to/build/gtk/desmume "/path/to/game.nds"
```

GTK3 loads the script when you open or reset the game. Choose GPU scale before starting x264 recording. It captures two screens stacked vertically at the DS aspect ratio, with separate audio. The default widescreen layout looks compressed horizontally in a 4:3 preview. Crop the top screen and correct its aspect ratio when exporting.

For example, 5× records 1280×1920. Use this command for a 720p top-screen video.

```sh
ffmpeg -i capture.mkv -vf "crop=iw:ih/2:0:0,scale=1280:720:flags=lanczos,setsar=1" \
  -c:v libx264 -crf 16 -pix_fmt yuv420p race.mp4
```

For UHD, 15× gives 3840×5760 stacked. Change `scale=1280:720` to `scale=3840:2160`. This requires considerably more CPU, memory and disk space. Test a short clip at low scale first. Changing resolution or stopping the script during recording ends the capture. The GTK3 host provides the drawing and race data functions used here. It does not include the Windows bitmap editor. The Cocoa frontend does not load this script.

## Adjust the layout

The defaults in [Config.lua](scripts/Config.lua) work without a settings file. The HD entry reads `config.json` beside the script at startup and keeps defaults for missing fields. To try a different pressed-button color, move the controls and display decimal speed, copy [config_hd.example.json](config_hd.example.json) to `config.json`. If you already have a configuration, merge the keys you want to keep. Reload the script after editing. HD mode never writes this file.

- `CUSTOM_HUD` uses `visible`, `position` and `scale` per widget. On the 640×360 layout, x starts at the left edge and y is relative to the bottom. For example, `{ "x": 13, "y": -352 }` places the item 13 units from the left and 8 from the top. Keep `SCREEN_SIZE` at its default when increasing GPU resolution.
- `INPUT_DISPLAY_COLORS` and `BOOST_COLORS` take RGBA values such as `"#82EBFFFF"`. The last two digits set opacity.
- `MISC` controls decimal speed, the slash in km/h, time labels and whether to hide inputs after the finish.
- `ORIGINAL_HUD` controls the game's native widgets. If you restore a native timer, hide its counterpart in `CUSTOM_HUD` to avoid duplicates. `HACKS.aspect_ratio` defaults to `"widescreen"`.

## How it works

[HdRace.lua](scripts/HdRace.lua) uses [Memory.lua](scripts/Memory.lua) for the European, US, Japanese and Korean layouts. It checks the region and race pointers before sampling. The only writes are presentation settings for native widgets and aspect ratio. The HD entry does not run the classic gameplay options, camera controls or social overlays. Stop the script and reset the game to restore native presentation.

Inputs come from the emulated controller. Watching a ghost does not automatically reconstruct its steering inputs. The display buffers two samples to match the recorder's timing. Windows can draw before the after-emulation callback, so it stages the next buffered sample early. Repainting never advances the queue. [HdHud.lua](scripts/HdHud.lua) lays out vector [numbers and labels](scripts/HdFont.lua), [controls](scripts/HdControls.lua) and [items](scripts/HdItem.lua). The item display covers zero to three Mushrooms in time trials.

The classic script is by MKDasher with contributions from Pikalex. The HD entry reuses the project's configuration and memory layouts and ports the vector designs from the macOS recorder. It needs no additional image files or installed fonts.

## Test without a game

From the repository root, run these checks with Lua 5.1 and 5.4.

```sh
lua tests/hd_race.lua
lua tests/hd_display.lua
lua tests/hd_entry.lua
```

These tests use simulated race data and a drawing recorder. They check regional layouts, presentation writes, buffered inputs, race transitions, configuration merging and callback order. For a visual check, capture a brief race and finish at two different GPU scales. Check the holes in the digits, the edges of the D-pad and the split rows at full pixel size.
