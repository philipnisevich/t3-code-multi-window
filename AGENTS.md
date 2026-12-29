# Installing T3 Code Multi-Window

You were asked to install this app on the user's Mac. `install.sh` does all the work; your job is to run it safely and report the result.

## Rules

- You are probably running inside the user's regular T3 Code app. Never quit, restart, replace or signal it, and never write to `~/.t3`.
- Never kill processes by name or pattern.
- No `sudo`, Homebrew or shell profile edits. The script keeps its tools in `~/t3-multi-window-build`.
- Do not edit the script or the patches to get past an error. Report the exact error instead.

## Steps

1. Confirm that you are on the user's Mac: `uname -s` prints `Darwin`. If not, stop and tell the user to start a thread on their Mac.
2. Run `xcode-select -p`. If it fails, ask the user to run `xcode-select --install`, finish the dialog, and tell you when it is done.
3. If `/Applications/T3 Code Multi-Window.app` already exists, ask the user before you replace it. Do not delete it yourself without a yes.
4. From this repo, run `bash install.sh` as a background command and wait for it to finish. It downloads several GB. The build log is `~/t3-multi-window-build/build.log`.
5. Check the result:
   - The script ended with `Done.`
   - `/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "/Applications/T3 Code Multi-Window.app/Contents/Info.plist"` prints `local.t3code.multi-window`.
   - `ps -axo pid,comm | grep "T3 Code Multi-Window.app/Contents/MacOS"` shows it running.

## Tell the user

- Whether it is installed and running, and anything you could not check.
- Open another window with **File → New Window**.
- The app starts empty. Give them the matching steps from "See your existing threads" in the README. They do these in the app themselves; never ask for a pairing link or code in chat.
- They can delete `~/t3-multi-window-build` to free up space. Ask before you do it for them.
