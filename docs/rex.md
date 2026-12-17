# Rex: one session per project

Run Pi or Claude Code **on the project host**. Reopen the same Rex session on your Mac or iPhone to check on it. Opening another agent starts another process; it does not attach to the first one.

## Work with Pi from Neovim

Start `pi` in the project's agent tab. Use your installed skills directly, including `/skill:kriscard-mode` for engineering work and `/skill:kstack-orchestrator` for explicit delegation.

In Neovim, use `Space vr` or `Space va` to copy a relative or absolute file reference. Select code and press `Space vf` to copy a fenced excerpt. `Space vs` previews a reference or selection and pastes it into a Rex block without submitting. Confirm the target is running Pi before pasting.

After external edits, `Space vc` checks clean buffers for changes. `Space vq` imports a file of `path:line:column: finding` lines into quickfix. Use Git-relative paths and navigate with `]q` and `[q`.

## Set up a host

1. Install Rex and the agent on that host. Make sure `pi` or `claude` works in a fresh login shell. On Mac, if `rex` isn't on PATH and you installed Rex in `/Applications`, link the bundled CLI once (`~/.local/bin` is on PATH in these dotfiles):

   ```sh
   mkdir -p ~/.local/bin
   ln -s '/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex' ~/.local/bin/rex
   rex version
   ```
2. From the dotfiles repo, run `dotfiles sync`. Check that `~/.config/rex/init.lua` links to `home/.config/rex/init.lua`. On a custom XDG setup, make the config available at `$XDG_CONFIG_HOME/rex/init.lua` on the **server**.
3. Choose a default **on the host**, not in git. Run `printf 'pi\n' > "${XDG_CONFIG_HOME:-$HOME/.config}/rex/project-agent"` on personal or replace `pi` with `claude` on work. Both launch paths honor this preference. Remove this file for automatic Pi → Claude → shell in a project tab, or a picker when opening a split. Its value is an executable name from those two choices, not a shell command.
4. Run `rex config check && rex config reload`, then `rex keymap`. The latter shows config bindings; a client shortcut set in the app can still override one. Check `rex config check` for the actual resume rules on this server; reconnecting to a live process does not need a restart rule. If Pi is not listed, use `pi --resume` in the project directory after a restart. After a server upgrade, check the rules again and test recovery with a disposable conversation before relying on it.
5. From the project directory, create a session once: `rex new dotfiles -c "$PWD"`. Switch to it in Rex. At the shell prompt, open **Open Project Agent** from the palette or use the shortcut below. It opens a right split in the focused terminal's directory. If the shell hasn't reported a directory yet, wait for the prompt and retry.

## Where to edit

Under `home/.config/rex/`, `init.lua` loads the following modules with `require`:

| File | Responsibility |
| --- | --- |
| `kriscard/projects.lua` | Saved projects and tab layouts. This is the complete Rex project list. |
| `kriscard/actions/open_project.lua` | Show the project picker and select or create the session. |
| `kriscard/settings.lua` | Prefix, theme filename stem, Mac font family, fallback, and size. |
| `kriscard/keymaps.lua` | tmux-style shortcuts and exclusive resize mode. |
| `kriscard/actions/project_agent.lua` | Launch Pi or Claude in the focused project; the host-local `project-agent` file still chooses which. |
| `kriscard/actions/mac_preferences.lua` | Apply client appearance and activity preferences on demand. |

For another palette action, add a file under `kriscard/actions/`, require it in `init.lua`, and only add a keymap if you need a shortcut. After adding files, Stow them before checking and reloading the config.

## Saved projects (Cmd+K)

Open **Open Project** from the palette or press **Cmd+K**. The list includes projects even when they aren't running. A matching session name is reused; otherwise Rex creates the named tabs in the project directory and runs each tab’s configured shell command once. Every saved project starts with three tabs. The third, `agents`, uses the host preference first. Without one it tries Pi, then Claude Code on the project shell’s PATH, otherwise the shell stays open. Existing sessions keep their current layout. Opening a project never pulls Git changes automatically; the Roofr dev tab still starts `yarn dev`. Press Escape to cancel without opening anything. Use prefix + `e` for sessions outside the catalog.

Edit `home/.config/rex/kriscard/projects.lua`. Add a row with a unique `name`, a `group`, a `cwd`, and a `tabs` layout. Reuse `development` for editor/lazygit/agents or `shells` for terminal/scratch/agents. Run `rex config check && rex config reload` after edits. Rex does not read Herdr’s TOMLs, invoke a Python catalog helper, or depend on another terminal’s config. Its Catppuccin palette is local to Rex too.

## Keyboard

Prefix = **Ctrl+A**, release, then press the key. Without a prefix, **Ctrl+H/J/K/L** focus the Rex pane to the left/down/up/right in the current tab. In a foreground Neovim, they navigate editor splits first and cross into the neighboring Rex pane at the edge.

| After prefix | Action |
| --- | --- |
| Ctrl+A or `a` | Send literal Ctrl+A |
| `h j k l` | Focus left/down/up/right |
| Shift+backslash / backslash (US layout) | Split right / down |
| `c` or `t` / `n` or Ctrl+L / `p` or Ctrl+H | New / next / previous tab |
| `,` / `b` | Rename tab / toggle sidebar (Mac) |
| `1`–`9` / `0` | Jump to tab 1–9 / tab 10 in the current session |
| `[` or Escape | Enter copy mode |
| `z` | Toggle pane zoom |
| `e` | Switch between running sessions without stopping agents |
| `d` | Close the current session and stop its processes (not a tmux-style detach) |
| Cmd+K (no prefix) | Open Project: search saved projects, create their tabs on first open, or return to the running session |
| Shift+A | Open Project Agent |
| Shift+H/J/K/L | Resize once |
| Shift+R | Enter resize mode; repeat `h j k l`, Escape to leave |

## Mac appearance and activity

For persistent navigation, use **Settings → Interface → Toolbar → Layout → Left**. If the sidebar is hidden, run **Toggle Sidebar** from the command palette. The sidebar lists open sessions and tabs; `Cmd+K` still opens saved projects.

Install **MonoLisaCode** (licensed separately) and **Symbols Nerd Font** first. In the **local Mac session** open the command palette (Cmd+Shift+P) and run **Apply Mac Terminal Preferences**. This sets 14 pt type, ligatures, the symbol fallback, 8×6 pane padding, tab activity, and Dock badges, and turns activity sounds off. It requests import of the Rex palette from `~/.config/rex/themes/`; in **Settings → Themes** check that the imported Catppuccin Macchiato palette is selected as the dark theme. Rex may call it **Imported Theme** (Macchiato background `#24273a`). Changing the Rex theme does not change Ghostty. Use dark appearance to keep it active. No client preferences are written during config load. Leave system notifications at your preferred level; indicators depend on what the program reports. You do not need to enable remote control just to configure your own Mac.

## Check in from iPhone

For a first-time setup, follow [Check on a running Pi session from your iPhone](rex-iphone.md). It walks through pairing, a cellular test, troubleshooting, and how to turn access off.

1. On the **personal Mac**, in Settings → Server → Tailscale enable **Serve over Tailscale** and **Limit access to your Tailscale account**. Wait for Settings → Server → Remote Address to show a ready endpoint. Keep the host awake and reachable.
2. Connect the iPhone to the authorized tailnet. Use the Mac's pairing QR code, or **Add Remote Host** in Rex for iOS with the displayed address. Treat this as terminal access, not a read-only dashboard.
3. Select the existing project session. To test, start `date; sleep 15; date` in a spare shell on the Mac, turn off Wi-Fi on the phone, and look for the second timestamp over cellular. Disconnect the phone and confirm the session still exists on the Mac.
4. On iOS, import `home/.config/rex/themes/catppuccin-macchiato.conf` through **Settings → Themes**, select it as the dark theme, and tune the font size under **Terminal** for portrait. Don't run the Mac preferences action on iOS.

Disable **Serve over Tailscale** on the host to stop serving remotely. Do not add a work machine to your personal tailnet or pair a personal phone unless your employer explicitly permits it; use the approved identity, network, and device. For a personal Linux host follow the [SSH setup](https://www.superlogical.com/rex/docs/linux/remote-access), not the Mac pairing steps.
