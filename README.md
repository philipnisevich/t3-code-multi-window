# T3 Code Multi-Window

An unofficial Mac build of [T3 Code](https://github.com/pingdotgg/t3code) that can open several windows at once. It installs beside the regular T3 Code app and keeps its own data. It is not made or supported by T3 Tools, Inc.

## Install it with your agent

Paste this into T3 Code, on the Mac you want to install it on:

> Install T3 Code Multi-Window on this Mac from the private repo https://github.com/philipnisevich/t3-code-multi-window. Clone it with `gh repo clone philipnisevich/t3-code-multi-window`, then follow its AGENTS.md.

You need access to this repo, and the [GitHub CLI](https://cli.github.com) signed in on that Mac (`gh auth login`).

## Install it yourself

You need a Mac with about 12 GB free and Apple's Command Line Tools (`xcode-select --install`).

```sh
gh repo clone philipnisevich/t3-code-multi-window
cd t3-code-multi-window
bash install.sh
```

The script downloads T3 Code's source, applies the two patches in `patches/`, builds the app, puts it in Applications and opens it. It does not use `sudo`. If it stops, it says why, and you can run it again.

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
- The build and install steps worked on an Apple silicon Mac. Intel Macs, and Macs without Rust (the script downloads a private copy), are untested.

## Free up space

```sh
rm -rf ~/t3-multi-window-build
```

## Uninstall

Quit the app, then run:

```sh
rm -rf "/Applications/T3 Code Multi-Window.app" ~/.t3-multi-window "$HOME/Library/Application Support/t3code-multi-window"
```

T3 Code's source is under the [MIT License](LICENSE). The T3 Code name and logo belong to T3 Tools, Inc.
