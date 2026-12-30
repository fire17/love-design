# Engine, safety and maintenance

## What runs where

Love Lens compiles the local Love fork's current .blood source. The decision functions live in [rules.blood](taste/rules.blood) and [catalog.blood](taste/catalog.blood). The latter is generated from the 27 original profiles by [generate.py](generate.py). The compiled module has no WebAssembly imports. The native budget app links the same source as a static library. The product host uses HTML, CSS and JavaScript, and both native hosts use Swift and system AppKit. Kiln is a controlled UI sample. The skill is an instruction set plus optional local tools. The work recreates techniques and decision rules. It is not binary or feature compatibility with any external editor.

There is no package installation, hosted inference, remote font, provider API or downloaded skill in this kit. Opening Studio needs a browser with WebAssembly. Running the optional command line helper needs Node with built-ins. Refresh, assembly and repeatable browser tests use Python 3 and its standard library. A source rebuild requires the existing Love toolchain and matched LLVM. macOS builds use the Apple developer tools. The existing Love Ways installation supplies optional workflow tracking. Each of those is a runtime or build prerequisite for the relevant route.

## Decisions

The stage table enforces one choice for the story, structure, visual treatment and verification. Each candidate carries a tier prior, density, novelty, motion and applicable contexts. Context adds 13 points. An explicit request adds 7 and selects that compatible recipe. Deviations cost 3, 2 and 2 points per unit respectively. Date breaks ties. Motion and depth have hard minimum settings. Native structure starts with the native convention unless an eligible alternative was explicitly requested. The scores rank candidates and have no statistical calibration.

Weights start at 10 on a bounded 0–20 scale in each context. Only a non-tied blind human vote with an explicit reason updates the replay. The selected reason targets 100 and the others 35. The prediction is 100w / (w + 10). The update uses the prediction error times 0.04 or 0.07, rounded toward zero at the update step. The resulting offset modifies the candidate ranking. Undo removes the latest entry and recomputes everything from the retained history. Scores, manual notes and agent opinions do not become hidden training labels. This is an adaptive preference heuristic. There is no gradient training of model parameters, background process, reinforcement model or automatic code update. The 160-entry limit means the oldest influence expires.

## Safety boundary

- Studio works as one local file. The policy in its head denies connections and form actions, allows hashed scripts and the local Wasm module, and embeds reviewed samples in opaque sandboxed frames with scripts only. There are no external assets. File links in the separate research document can open public pages if a reader explicitly follows them.
- Personal comparison reads two selected raster files. It verifies type and signature, requests a decode and checks pixel count. A 5 MiB file cap per image is applied before decode. The pixel cap is applied after decode. Use trusted images. Object URLs are released when the comparison is replaced or the page closes. Uploaded HTML, design files and scripts are never executed. Personal brief text is escaped before display. Exports happen on explicit download.
- Structured vote records contain only time, context, pair, choice, scores, reason, stage and flags. Browser local storage is device-local and unencrypted. A private window or a different file URL can have a separate or ephemeral history. CLI feedback reads at most 64 KiB from stdin, accepts only known fields, caps history and never loads arbitrary modules. The skill does not read user projects automatically.
- The research refresh reads the existing YouTube Memory database in read-only mode. It prints unreviewed candidates. Check sources manually before editing profile data. No viewer, browser trial or agent planner opens that database. The Studio embeds a private curated index including video names. Do not publish it unintentionally.
- Only the optional headless playback test starts an ephemeral localhost HTTP listener. It serves checked-in fixtures with an unpredictable path, checks the host, closes on completion and restricts requests to its embedded script. Hashes detect accidental changes and are not a proof of authorship. Never substitute unreviewed HTML or native code. Use the intended local browser binary. The existing owner map is independent of the product. No new account, plugin, provider, startup service or persistent hook was registered.
- Functional checks, source review and local signature checks are not a formal security audit. The ability of browsers or operating systems to perform their own system-level activity was not intercepted or certified. Do not give the skill network privileges just to use the catalog.

## Reproduce from the kit root

Run from the folder containing Studio.html. Set LOVE_BROWSER to the intended existing executable when using a different location. No server is needed for ordinary use.

```sh
node bench/test.cjs
python3 bench/cli-check.py
python3 bench/check.py
"Screen Budget.app/Contents/MacOS/ScreenBudget" --test
out=$(mktemp -d)
"Kiln.app/Contents/MacOS/Kiln" --test "$out"
```

The final command emits four screenshots in the private temporary directory. Retain only the evidence needed for a decision. The browser check exercises the actual sample event handlers via script. Hidden WebKit returns text at navigation completion. Chromium screenshots and width checks are separate evidence. The check intentionally refuses changed sample hashes. Review any new fixtures before generating a new manifest.

To change the catalog, keep profile IDs consecutive and stable, preserve the four roles, and use existing groups or extend the stage and preference maps. Maintain the tests alongside intentional formula changes. The catalog and formulas are authored locally. For a source build use a fresh copy, choose the existing Love Lens launcher via LOVE if needed, and run the following.

```sh
sh source/build.sh
sh source/mac.sh
sh source/kiln.sh
node bench/test.cjs
python3 bench/cli-check.py
```

The first script regenerates the numeric catalog, compiles WebAssembly and the static library offline, updates the bundled kernel and rebuilds the standalone page. The other two build locally signed macOS apps. To change the UI alone, edit source/studio.html or source/studio.js and run `python3 source/assemble.py`. Packaging computes the inline hashes from trusted inputs. Building and refreshing are separate actions.

For the next platform keep the same score fixtures in bench/test.cjs and the scenario IDs in bench/brief.txt. Supply a native view adapter for selection, commit, disabled conditions, keyboard focus, undo and the larger text case. Re-run the same scripts where supported and record untested platform paths separately. No Windows, Linux or mobile device run is asserted.
