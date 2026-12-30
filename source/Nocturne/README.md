# Nocturne

An offline, illustrated Mac observing journal for a fictional session. Sky scenes and times are examples. This app uses AppKit and Swift without packages. Launch Nocturne.app on macOS 14 or later with Apple silicon.

Use left and right to move between scenes. Press **S** to toggle a bookmark, **U** to undo the last change, **1** for Sky and **2** for Tonight. Tonight lists the scenes by viewing time across midnight. Bookmarks last until the app closes. Motion follows the Mac Reduce Motion setting.

To rebuild on an Apple silicon Mac with Swift, run `./build.sh`. A local ad hoc signature is used. For the offscreen test, use `swiftc View.swift test/main.swift -o test/check && (cd test && ./check)`.
