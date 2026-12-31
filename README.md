<img src="icon/icon.png" width="128" alt="T3^2 icon: two stacked windows, the front one showing T3">

# T3^2

> **Unofficial.** T3^2 is not affiliated with, endorsed by, or maintained by T3 Tools, Inc. For the official app, go to [t3.codes](https://t3.codes).

A Mac build of [T3 Code](https://github.com/pingdotgg/t3code) that can open several windows at once. It installs beside the regular T3 Code app and keeps its own data.

## Install it with your agent

Paste this into T3 Code, on the Mac you want to install it on:

> Install T3^2 on this Mac from the public repo https://github.com/philipnisevich/t3-squared. Clone it with `git clone https://github.com/philipnisevich/t3-squared.git`, then follow its AGENTS.md.

## Install it yourself

You need a Mac with about 12 GB free and Apple's Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/philipnisevich/t3-squared.git
cd t3-squared
bash install.sh
```

The script downloads T3 Code's source, applies the two patches in `patches/`, builds the app, puts it in Applications and opens it. It does not use `sudo`. If it stops, it says why, and you can run it again.

## Upgrade from T3 Code Multi-Window

This is the same app under a new name, and it uses the same data folders. Quit the old app and move it to the Trash before you run the installer. Because the name changed, macOS may ask for keychain access or you may need to add your saved environments again.

## Open more windows

Choose **File → New Window**, or press **Cmd+K** and run **New window**.

## See your existing threads

The app starts empty. Connect it to the T3 server you already use, and both apps show the same live threads. Deleting a thread in one deletes it in the other.

- **T3 runs on a remote machine you reach over SSH:** update that machine to T3 0.1.18 first. Then, in this app, open **Settings → Environments → Add environment → SSH** and enter the host and username you use for SSH.
- **T3 runs on this Mac:** in the regular app, open **Settings → Sharing & access**, turn on **Network access** (the app restarts) and create a pairing link. In this app, add an environment with that link. Keep the regular app open while you use this one.

## Good to know

- It does not update itself. It is built from T3 Code 0.1.18.
- T3 Connect sign-in is not included.
- `t3code://` links still open in the regular app.
- macOS asks for permissions such as the microphone again, because this is a separate app.
- On macOS 26 or newer without Xcode 26, macOS may draw some sizes of the icon on a grey tile.
- The build and install steps worked on an Apple silicon Mac. Intel Macs, and Macs without Rust (the script downloads a private copy), are untested.

## Free up space

```sh
rm -rf ~/t3-multi-window-build
```

## Uninstall

Quit the app, then run:

```sh
rm -rf "/Applications/T3^2.app" ~/.t3-multi-window "$HOME/Library/Application Support/t3code-multi-window"
```

T3 Code's source is under the [MIT License](LICENSE). The T3 and T3 Code names and logos belong to T3 Tools, Inc., and the license does not cover them.
