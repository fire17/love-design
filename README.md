# Love Design

Compare interface ideas side by side. Record what won, why it worked and how it changes the next suggestion.

[Open the demo](https://fire17.github.io/love-design/) · [Love Apps](https://github.com/fire17/love-apps) · [Love language and SDK](https://github.com/fire17/Love/tree/love/love)

## Try it

Compare two screens for the same task in Studio. Explain which design gets the first action right. Inspect the ranking rules in source/taste.

Studio has a Hebrew interface. Screen Budget, Kiln, Field Atlas and Nocturne are Mac examples. The ranking uses local heuristics.

For offline use, open [docs/index.html](docs/index.html) in a current browser. The HTML includes the web runtime.

[How the ranking works](source/Engineering.md) · [Field Atlas](source/Atlas) · [Nocturne](source/Nocturne). Run `sh source/build.sh` with LOVE set to your compiler launcher. On macOS, the Screen Budget build uses the resulting static library. Build the Field Atlas library with `sh skill/love-design/engine/love/build.sh` before `sh source/Atlas/build.sh`. The browser edition is self-contained.


## For agents

Start with the example above. Read the relevant source and tests before changing anything. Use a scratch directory for generated outputs and report the revision, platform and observed result. Ask before accessing personal data, using paid services or enabling persistent integrations.
