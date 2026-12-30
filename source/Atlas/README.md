# Field Atlas

Open **Field Atlas.app** on an Apple silicon Mac running macOS 14 or later. This is an ad hoc signed local sample. All four illustrated journeys, route measurements and map locations are fictional. Use the map for exploring the sample only.

### Take a tour

- Use the round arrows to browse editions, then choose **Explore route**. Select any stop, mark it visited or reopen it. The next unvisited stop comes from Love.
- In **Map**, drag or scroll to pan and pinch to zoom. Choose a route marker to change the preview. Use the target button to reset the view.
- Toggle a bookmark to keep a route in **Library**. Choose a row to see its print, then click **Open journey**. Bookmarks and visits are held in memory and reset at quit.
- Press **1**, **2** or **3** to switch sections. Left and right arrows browse the current section. Tab and Shift-Tab move focus. Return or Space activates a focused control. **S** toggles the current bookmark. **U** undoes a change while its confirmation is visible. Escape dismisses a confirmation or takes you back.

### Build and verify

The Swift source draws the artwork and native AppKit interface. The Love library supplies next_item, mark_done, mark_open and finished_count. There are no network calls or third-party runtime dependencies.

Run `./build.sh` with the Swift compiler from Xcode or Command Line Tools. If the Love archive lives elsewhere, set `FLOW_LIB` to its absolute path. The app icon can be regenerated from the illustration code by building without a cached Atlas.icns.

From the sample directory, run these commands to verify the signature and exercise the app offscreen. Captures go in the working directory of the test process.

```sh
codesign --verify --strict --verbose=2 'Field Atlas.app'
executable="$PWD/Field Atlas.app/Contents/MacOS/Field Atlas"
mkdir -p captures
(cd captures && "$executable" --capture)
```

The test process uses prohibited activation, keeps its test window hidden and checks all 16 itinerary stops, undo, route and map changes, bookmark removal and recovery, keyboard navigation, accessibility control count and scaled pointer events. The normal app respects the macOS Reduce Motion setting.
