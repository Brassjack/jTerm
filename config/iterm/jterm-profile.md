# iTerm2 setup for jTerm

The prompt, dashboard, and `eza` listings use **Nerd Font glyphs**. Without a
Nerd Font selected in iTerm2 you'll see tofu boxes (□) instead of icons. The
font is installed for you by `install.sh` (Brewfile cask
`font-jetbrains-mono-nerd-font`) — you just have to point iTerm2 at it.

## 0. Automatic (what `install.sh` does for you)

`install.sh` handles the font end-to-end so it's reproducible on any machine.
During install you pick a colour theme; `jterm-theme` then:

1. Generates a **Dynamic Profile** at
   `~/Library/Application Support/iTerm2/DynamicProfiles/jTerm.json` with the
   Nerd Font (`JetBrainsMonoNFM-Regular`) **and the chosen theme's colours on a
   true black background**. iTerm2 hot-loads this file.
2. Sets that profile as the **default** (`defaults write com.googlecode.iterm2
   "Default Bookmark Guid" …`) so new windows use it automatically.

Switch themes later with `jterm-theme <name>` (then restart iTerm2).

**On a fresh setup** (iTerm2 not yet launched) this just works — open iTerm2 and
icons render.

**If iTerm2 was already running** when you installed, it caches preferences and
rewrites them on quit, so the new default won't apply until you **fully quit
iTerm2 (⌘Q) and reopen it**. (This is an iTerm2 limitation, not a jTerm bug —
it's why the font is shipped as a Dynamic Profile rather than poked in live.)

If you ever need it on the current tab without restarting:
**iTerm2 menu ▸ Profiles ▸ jTerm**.

## 1. Set the font manually (the important gotcha)

1. **iTerm2 ▸ Settings…** (`⌘ ,`) ▸ **Profiles ▸ Text**
2. Under **Font**, pick **`JetBrainsMono NFM`** (the Mono Nerd Font variant).
   Size **13–14** is a good start.

> ⚠️ **The #1 mistake:** the Homebrew cask registers the family as
> **`JetBrainsMono NFM`** / `JetBrainsMono NF` / `JetBrainsMono NFP` — **not**
> "JetBrainsMono Nerd Font". If you pick plain **"JetBrains Mono"** you get a
> nice font with **no icons** (tofu). Use the **`NFM`** one (Mono = fixed-width
> icons that align in `eza` columns).
>
> Variants: **NFM** = Mono (best for terminals), **NF** = full (some
> double-width icons), **NFP** = proportional. Fallback family if you prefer:
> **`FiraCode Nerd Font`** (also installed).

3. (Optional) Leave **Use ligatures** on for `=>`/`!=` ligatures.

## 2. Colours — themed, already applied

The **jTerm** dynamic profile ships a full ANSI palette (background `#000000`,
the 16 ANSI colours, cursor/selection) for whichever theme you chose, so you
don't need to pick a colour preset — selecting the jTerm profile gives you the
theme.

- Change theme with `jterm-theme <solarized|tokyonight|gruvbox|catppuccin>`,
  then restart iTerm2.
- To tweak a palette, edit `config/themes/<name>.theme` and re-apply.
- Ensure **Profiles ▸ Terminal ▸ Report Terminal Type** is `xterm-256color`.

## 3. Window & behaviour (optional, nice-to-have)

- **Profiles ▸ Window ▸ Transparency**: a touch (5–10%) + **Blur** looks great
  behind the dashboard.
- **Profiles ▸ Text ▸ "Draw bold text in bright colors"**: on.
- **General ▸ Selection ▸ Applications in terminal may access clipboard**: on,
  if you want `pbcopy`-style flows.

## 4. Verify

Open a new tab. You should see the jTerm banner, a fastfetch dashboard with an
Apple logo and icon-prefixed keys (), and a two-line prompt ending in `❯`.
If icons are boxes, re-check step 1.
