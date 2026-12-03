## 🚴‍♂️ BC2 Virtual Shifter Bridge

A small Python app that turns the CYCPLUS BC2 Bluetooth controller into a working virtual shifter for MyWhoosh.

It connects to the BC2 over Bluetooth, listens for the upshift and downshift buttons, and sends keyboard presses which match MyWhoosh’s built-in virtual shifting controls.

Perfect for setups like a Saris H3 or any trainer that doesn’t have built-in shifting.

## 🧩 Features

- Maps upshift → `k`, downshift → `i` (MyWhoosh defaults). Both keys can be changed in the window.
- Small window showing the connection status and your latest shifts
- Reconnects automatically if the BC2 isn’t found or the connection drops, instead of closing
- Runs on Windows and Linux (including Wayland and immutable distros like Bazzite)

## ⚙️ Requirements

- A Bluetooth Low Energy (BLE) adapter
- Python 3.9+ (the Linux installer takes care of this for you)

## 🚀 How to Use

Wake Up/Reset Shifter: Hold both the UP (+) and DOWN (-) buttons simultaneously for about 5 seconds.
The app connects on its own. The status shows **Connected** when it is ready, then start riding in MyWhoosh (or your preferred app).

### 🪟 Windows

```
py -m pip install bleak pyautogui
```

Double-click `bc2_virtual_shifter_gui.pyw` to open the app with no terminal window.

Prefer the original command-line script? `python bc2_virtual_shifter.py` still works (if it fails to connect the first time and closes, run it again).

### 🐧 Linux

One-line install:

```
curl -fsSL https://raw.githubusercontent.com/dxD7/CYCPLUS-BC2-Virtual-Shifter/main/linux/install.sh | bash
```

Then open **BC2 Shifter** from your app menu, or run `bc2-shifter`.

The installer works on Debian/Ubuntu, Fedora, Arch and their derivatives. On immutable distros (Bazzite, Silverblue, Kinoite) it sets up a [distrobox](https://distrobox.it) container so nothing on the base system is changed. It also sets up permission to send key presses; if it asks you to, log out and back in once.

Key presses are sent through `uinput`, so they work on Wayland and in Steam Game Mode, not just X11. Keys must be plain names like `k`, `i`, `up` or `space`.

To remove it:

```
curl -fsSL https://raw.githubusercontent.com/dxD7/CYCPLUS-BC2-Virtual-Shifter/main/linux/install.sh | bash -s -- --uninstall
```

<details>
<summary>Linux troubleshooting</summary>

| What the app says | What to do |
|---|---|
| **Not found. Hold + and − for 5 seconds** | Wake the BC2, and check that Bluetooth is on (`bluetoothctl power on`, or `rfkill unblock bluetooth`). |
| **Can't reach Bluetooth service** | BlueZ isn’t running or isn’t reachable. Check that `bluetoothctl show` lists an adapter. |
| **No access to /dev/uinput** | Log out and back in. If it persists, re-run the installer. |
| Shifts show up but MyWhoosh doesn’t react | Make sure the MyWhoosh window has focus; the keys go to whichever window is active. |

</details>

## 💡 Notes

Original script tested on Windows 11 with Python 3.13.9 and MyWhoosh using a Saris H3.
Linux version tested on Bazzite (KDE, Wayland).

## 🧠 Background

I bought the BC2 thinking it would just work for virtual shifting in MyWhoosh with my Saris H3 — turns out, it didn’t. After a lot of trial and error (and some help from ChatGPT and Gemini), I wrote this little script to make it all work properly.

Nothing fancy, but it does exactly what I needed — so I’m sharing it in case it helps someone else.

The window, automatic reconnect and Linux version were added later with help from Claude.

## 📄 License

GPL-3.0, see [LICENSE](LICENSE).
