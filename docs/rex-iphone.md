# Check on a running Pi session from your iPhone

Pi runs on your Mac. Rex on your iPhone opens the **same terminal**: you can read its output and answer a question, then disconnect without stopping Pi. This is full terminal access, not a read-only preview. Use this guide for your personal Mac; only connect a work host or phone if your employer approves.

## 1. Get the Mac ready

- Open Rex on the Mac. Switch to the project where Pi is already running and note the **Rex session name**. If you see Pi’s prompt, leave it there; don’t quit Pi.
- Open **Rex → Settings → Server → Tailscale**. Turn on **Serve over Tailscale**, sign in to your personal Tailscale account if prompted, and enable **Limit access to your Tailscale account**. Your *tailnet* is the private network you’ll connect the phone to. No router port forwarding is needed.
- Open **Settings → Server → Remote Address**. Wait for the address and certificate to be ready. Leave the pairing QR code visible, or copy the displayed address for manual entry.
- Leave the Mac powered, awake, and online. For a short test, running `caffeinate -i -t 600` in a spare Mac terminal prevents idle sleep for ten minutes. Keep a MacBook’s lid open.

## 2. Pair the iPhone

1. **Get Rex for iOS through the beta.** The [official installation page](https://www.superlogical.com/rex/docs/installation) says iOS requires separate enrollment. Follow the iOS enrollment instructions in the Rex Beta Discord, then use the installation instructions you receive. Having Rex on your Mac does not grant iOS access automatically.
2. Install **Tailscale** from the App Store. Open it, sign in with the **same personal account**, allow its VPN configuration if prompted, and connect.
3. Use the pairing QR code shown by Rex on the Mac. If scanning doesn’t open Rex, open Rex on iPhone, choose **Add Remote Host**, and enter the Mac’s **Remote Address** exactly as shown.
4. Select the Mac, then the **existing Rex session** you noted above. Open its Pi tab or pane. **Don’t choose Open Project Agent**: that starts a second process. You don’t need to enable the iPhone’s **Remote Control** preference to view the Mac’s terminal.

## 3. Prove it works away from home

1. In a **spare shell tab in that same Rex session** on the Mac—not in Pi’s prompt—run:

   ```sh
   for i in 1 2 3 4 5 6; do date; sleep 10; done
   ```

2. On iPhone, turn **Wi-Fi off**, leave cellular data and Tailscale on, and open that shell tab in Rex. Wait for **two new timestamps**. This verifies a live connection, not just a cached screen.
3. Return to the Pi tab on the phone. It should show the same conversation as the Mac. Switch away from Rex on the phone and confirm Pi is still there on the Mac. Don’t close the pane or quit the agent. Turn Wi-Fi back on when done.

## Match the Mac appearance

Tailscale connects the phone to the Rex server; it does not sync app preferences. Sessions, running programs, and the project catalog belong to the selected host. The theme, fonts, text size, and interface layout belong to each client. Server bindings that invoke a client action require that action on iOS; a keyboard shortcut also needs a keyboard that can send it.

1. Copy the **contents** of the theme, not the filename. On Mac, `pbcopy < ~/.config/rex/themes/catppuccin-macchiato.conf` makes the text available on iPhone if Universal Clipboard is enabled. Alternatively, open the file as text on the phone and copy all lines.
2. In Rex for iOS go to **Settings → Themes → Custom Themes → Import from Ghostty**. Paste the theme text, save it, then choose the imported palette under **Dark Theme**.
3. Set **Settings → Interface → Color Scheme → Dark** (or Auto when iOS itself is dark). Enable **Tint with Theme** if you want the surrounding interface tinted as well. In **Terminal**, pick a font available on the phone and adjust the size; importing the colors does not install MonoLisaCode.
4. To verify, open the same running project on both devices. Check for the Macchiato terminal background (`#24273a`) on the phone and the same live pane output. Open **Open Project** from the phone’s palette and cancel without launching anything to check project discovery. Don’t run **Apply Mac Terminal Preferences** on iOS.

## If it doesn’t connect

| Symptom | What to check |
| --- | --- |
| No ready address or QR code | Look at Rex’s Tailscale status on the Mac for a sign-in or device-approval request. Wait for certificate readiness before retrying. |
| Works at home, not on cellular | Check cellular data and Tailscale on the phone, confirm the account matches, and make sure the Mac hasn’t slept. Use the address Rex displays, not a home LAN address. |
| Connected, but Pi isn’t there | Check the selected **host, session, and tab** against the Mac. If the Mac rebooted, confirm Pi is actually running before starting a replacement. |

**To stop remote access:** turn off **Serve over Tailscale** in Rex on the Mac. Simply closing Rex on the phone doesn’t disable serving. You can continue working in Rex locally.

References: [Rex Mac server settings](https://www.superlogical.com/rex/docs/reference/mac-settings) · [Rex iOS host actions](https://www.superlogical.com/rex/docs/reference/ios-actions).
