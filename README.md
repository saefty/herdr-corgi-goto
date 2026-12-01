# Corgi · Go to for Herdr

<p align="center"><img src="docs/screenshots/hero.webp" width="100%" alt="Corgi Go to: the empty box with the agent that needs you and the Back row, and a pasted pull request link that is already open" /></p>

<p align="center"><sub>✓&nbsp;Free,&nbsp;MIT &nbsp;·&nbsp; ✓&nbsp;Runs&nbsp;locally &nbsp;·&nbsp; ✓&nbsp;herdr-app&nbsp;0.1.16+</sub></p>

Part of [Corgi](https://github.com/saefty/herdr-corgi), a set of Herdr mods that plug into each other.

A ⌘⇧P box for Herdr that finds what you already have open before it opens anything new. Type a few words of an
agent's task, a repo name or a file, or paste a pull request link, and Enter takes you there. Agents, terminals, tabs,
spaces, local repos, pull requests, URLs, files and Herdr's own commands are in one list, ranked without a model.

Every picture on this page is the real app in a test window with invented repos (`acme/bookshelf`,
`acme/orbit-sync`, `acme/ledger`) and invented agents.

## What it does

### Find an agent by its task

**Which tab is the agent working on the reminder emails in?** Type a few words of what it works on. The agent comes up
first, with the line that matched, and Enter focuses it.

![Go to with "reminder mail": the agent "Add due-date reminders" first, with its task and "working · now"](docs/screenshots/agent.webp)

- Words match the agent's title, its task and what other mods know about the session, with simple stemming for
  English and German.
- Each row shows where it is and its state: needs you, working, idle, and for how long.
- Spaces, tabs and plain terminals are in the same list.

### Paste a pull request link

**Someone sent me a pull request link. Do I have it open already?** Paste it. If a space or an agent already works on that pull request,
"Already open" is the first row.

![A pasted PR link: "Already open" with the agent on it, "Review PR #7" and "Open in browser"](docs/screenshots/pr-link.webp)

- Understands pull request links, `owner/repo#123`, `repo#123` and `#123` (in the repo you are in), repo URLs and other URLs.
- With [PR review](https://github.com/saefty/herdr-corgi-pr-review) installed, the link also offers "Review PR".
- "Open in browser" shows the pull request's title when `gh` can read it.

### Open a repo or a folder

Type part of a repo name or paste a path. Go to shows the space that is already
open there, or opens the local clone as a new space.

![Left: "orbit" lists the open orbit-sync space with its tabs, then "Open orbit-web as space". Right: the path ~/code/orbit-web offers "Open orbit-web as space" and "Open orbit-web in VS Code"](docs/screenshots/repo.webp)

- Finds your clones under the folders in `goto.config.json`, and the owner of a bare repo name from them.
- A repo you have here or a folder also offers "Open … in VS Code" (IntelliJ IDEA for a Maven or Gradle project,
  Cursor, Zed).
- A repo you don't have yet offers "Clone", and a path that is not a folder says so instead of opening anything.

### Start an agent

**Can I hand this to an agent right away?** Type what it should do, with the space or repo in front if you want one. Enter
starts an agent with that as its task.

![The instruction "bookshelf: add retry to the mailer" offers "Start agent" in bookshelf and "Start agent in a new worktree"](docs/screenshots/start-agent.webp)

- It starts in the named space or repo, else in the one you are in, with the agent you pick most in Herdr.
- A second row does it in a new git worktree (`~/.herdr/worktrees/<repo>/agent-<words>`, branch `agent/<words>`).
- If an open agent already works on it, that agent comes first.

### Open a file at a line

**Where is the mail template?** Type parts of its path in any order and add `:12` for the line.

![The query "mailer tem:12" lists src/mailer/templates.js and a test file, both at line 12](docs/screenshots/files.webp)

- Searches the files of the repo you are in; `gp main` finds `git-panel/main.js`.
- With Power Tools' File Editor installed, the file opens in its pane in the tab you came from, at the line.
  Without it, it opens in your editor.
- With nothing typed, the files you opened lately from here are listed after what is open.

### Go back to the previous tab

**How do I get back to the tab I came from?** Open the box with nothing typed: what needs you is first, and "Back" is the
second row.

![The empty box: the agent that needs you first, then "Back: ledger · export, where you came from", then the other agents, spaces and terminals](docs/screenshots/back.webp)

- Enter still goes to the most urgent entry, so the Back row never gets in the way.
- With the floating block (see [Back and forward](#back-and-forward)), ⌃⌘← and ⌃⌘→ walk the tabs you visited.
- Herdr's commands and layouts are in the same list, with their keys.

### Hide names

**Can I share my screen without showing the names of my projects?** "Hide names" in Go to shows made-up names for spaces,
repos, branches, tabs and machines in the box.

![Left: the box with the real names. Right: the same box with made-up names such as keen-beacon and dusty-willow](docs/screenshots/hide-names.webp)

- The same real name always gets the same made-up one, and what you type still matches the real names.
- The names come back when Herdr starts again.
- With Power Tools' Hide Names installed, its ⌘⇧H hides them in Go to too.

## Details

### Use cases

- **You lost track of an agent.** Type "reminder mail" and the agent working on due-date reminders comes up first, with the
  line that matched.
- **Someone pastes a pull request link in chat.** Paste it here. If you already have a space on that repo, Go to shows it; if
  PR review is installed, it offers "Review PR".
- **You want to work on a repo.** Type part of its name. Go to finds the local clone under your code folders and
  opens it as a space, or shows the space that is already open there.
- **You want an agent on something.** Type what it should do ("bookshelf: add retry to the mailer") and Enter starts
  an agent with that as its task, in the named space or repo, else in the shown one. A second row does it in a new
  git worktree. If an open agent already works on it, that agent comes first.
- **You forgot a command.** Herdr's commands and layouts are in the same list.

### Features

- Searches agents, terminals, tabs, spaces, local git repos, layouts and app commands in one list.
- Understands pull request links, `owner/repo#123`, `repo#123`, `#123` (in the current repo), repo URLs, `owner/repo`,
  folders and other URLs. Finds the owner for a bare repo name from your clones.
- "Already open: …" comes first when what you ask for is open somewhere.
- A repo you have here and a folder also offer "Open … in VS Code" (or IntelliJ IDEA for a Maven or Gradle project,
  Cursor, Zed): the folder opens in the editor, with one click or Enter.
- Files of the repo you are in: type parts of a path in any order (`gp main` finds `git-panel/main.js`), add `:12` to
  go to a line. With nothing typed, the files you opened lately from here are listed after what is open.
- Back and forward: with nothing typed, "Back: <space> · <tab>" is the second row and takes you to the tab you came
  from. With the floating block below, ⌃⌘← and ⌃⌘→ (`goto.back`, `goto.forward`) walk the tabs you visited.
- Hide names for a screenshot or a screen share: "Hide names / Show names" in Go to (or `goto.hide-names`) shows
  made-up names for spaces, repos, branches, tabs and machines in the box. The same real name always gets the same
  made-up one; what you type still matches the real names. The names come back when Herdr starts again.
- A path that is not a folder opens nothing; one row says that there is no folder at that path.
- "Start agent: <text>" starts the agent you pick most in Herdr with the text as its task, optionally in a new
  worktree (`~/.herdr/worktrees/<repo>/agent-<words>`, branch `agent/<words>`).
- Ranking without a model: fuzzy matching on names plus word matching on what other mods know about a session,
  with simple stemming for English and German.
- Other mods can add their own rows, turn a pasted pull request link into "Review PR", switch between your setups (work and
  personal, say) before an action runs, and answer a question in plain words with one model call ("Ask"). Without
  any of them Go to still works on its own.

## Works with

Go to, [PR review](https://github.com/saefty/herdr-corgi-pr-review) and the [chat bar](https://github.com/saefty/herdr-corgi-chatbar) each work alone. Installed together, they plug into each other:

- With **PR review**, a pasted pull request link offers "Review PR" and opens it in the review layout, and reviews you started show up as "Resume review".
- With **Power Tools' File Editor** ([Herdr Power Tools](https://github.com/stefanoginella/herdr-powertools)) installed,
  a file opens in its editor pane in the tab you came from, at the line (it is split in when the tab has none).
  Without it, the file opens in the same editor as a folder does (VS Code, IntelliJ IDEA, Cursor, Zed or your own).
- With **Power Tools' Hide Names**, both use the same shared flag (`names.hidden`): its ⌘⇧H or palette entry hides
  the names in Go to too, and Go to leaves the toggle to it (no row of its own).
- With the **chat bar**, agents waiting on you show up as "Reply to …" and open their chat bubble.
- **Your own mod** can do the same: add rows, turn a kind of input into an action, or switch between your setups (and the environment agents start with) before an action runs.

## Requirements

- herdr-app 0.1.16 or newer, `git`, `find`, and `gh` (GitHub CLI) for pull request titles, owner lookup and cloning.
- For "Open in browser": `open` on macOS (part of the system), `xdg-open` on Linux (package `xdg-utils`).
- Optional, for "Open … in <Editor>": VS Code, IntelliJ IDEA, Cursor or Zed. On macOS the app in `/Applications` or
  `~/Applications` is enough; on Linux the editor's command (`code`, `idea`, `cursor`, `zed`) in `/usr/bin`,
  `/usr/local/bin`, `/snap/bin`, `~/.local/bin` or `~/bin`. Without one, the row is not offered.

## Install in three steps

<table>
<tr>
<td align="center" valign="top" width="33%"><h3>1</h3><b>Add the mod</b><br /><sub>With <a href="https://github.com/saefty/herdr-corgi">Corgi</a>: <code>corgi enable goto</code>. By hand: copy <code>mods/goto</code> to <code>~/.config/herdr-app/mods/</code>.</sub></td>
<td align="center" valign="top" width="33%"><h3>2</h3><b>Add the key</b><br /><sub>Corgi asks before it adds ⌘⇧P. By hand: merge <code>keys.json</code> into <code>~/.config/herdr-app/keys.json</code>.</sub></td>
<td align="center" valign="top" width="33%"><h3>3</h3><b>Check it</b><br /><sub>Corgi does this for you. By hand: <code>herdr-app check ~/.config/herdr-app/mods/goto</code>. Then press ⌘⇧P.</sub></td>
</tr>
</table>

Or tell your agent: `Read ~/.config/herdr-app/AGENTS.md, then add this mod: https://github.com/saefty/herdr-corgi-goto/tree/main`

By hand, step by step: copy `mods/goto` to `~/.config/herdr-app/mods/` and merge `keys.json` into
`~/.config/herdr-app/keys.json`. It binds ⌘⇧P to Go to and moves Herdr's palette to ⌘⌥⇧P (its commands also show up
in Go to). Then run `herdr-app check ~/.config/herdr-app/mods/goto`. The check starts no process and writes
nothing.

It runs `git`, `find` and `gh` (for pull request titles and owner lookup), `open` or `xdg-open` with the link when you pick
"Open in browser" and, when you pick "Open … in <Editor>" or a file, that editor. It lists a repo's files with one
`git ls-files` when the box opens (at most once a minute). It writes a small repo cache and the file lists of the
last three repos under `~/.config/herdr-app/data/goto/`.

## Back and forward

Go to remembers the tab (and its pane) you jump away from, so its "Back" row works on its own. For the keys, and to
remember every tab change and not only Go to's jumps, add a floating block to each layout you use
(`~/.config/herdr-app/layouts/<name>.json`, on the root node). The block draws nothing:

```json
"floating": [
  { "id": "goto", "content": { "mod": "goto" }, "edge": "bottom", "align": "end" }
]
```

Then bind `goto.back` and `goto.forward` in the `global` section of `keys.json` (the sample binds ⌃⌘← and ⌃⌘→,
which Herdr leaves free). It keeps the last 50 visits in the shared `goto.history`; closed tabs are skipped. Power
Tools' own Back and Forward (`back-and-forward.*`) keeps its history apart, so both can be installed.

## Settings

`~/.config/herdr-app/goto.config.json` (optional):

```json
{ "roots": ["~/code", "~/src"], "depth": 4, "cloneTo": { "default": "~/code" } }
```

`roots` are the folders searched for git repos, `depth` how deep, `cloneTo` where "Clone" puts a repo.

`editors` (optional) adds an editor of your own, or replaces a built-in one by its id (`vscode`, `idea`, `cursor`,
`zed`). Each is a program with its arguments, never a shell line:

```json
{ "editors": [{ "id": "nvim", "name": "Neovim", "folder": ["wezterm", "start", "--cwd", "{dir}", "nvim"],
                "file": ["wezterm", "start", "nvim", "+{line}", "{file}"] }] }
```

## Customize

Without touching code:

- **Where it looks for repos** and where "Clone" puts new ones: `roots`, `depth` and `cloneTo` in
  `goto.config.json` (above).
- **The key:** ⌘⇧P comes from `keys.json`. Bind `mod.open:goto` to any free key instead, and `goto.back` /
  `goto.forward` likewise.
- **What shows up:** install PR review or the chat bar and their rows appear. Your own mod can add rows too.

Changed the code itself? Your edits survive `corgi update`: Corgi merges your version, the old release and the new
one. `corgi diff goto` shows what you changed, and `corgi resolve goto` helps when an update and your edit touch the
same lines.

## Tests

`node --test mods/goto/test_*.mjs`

In a test home, a file `editor.dry-run` in the Herdr home makes "Open … in <Editor>" start nothing: a toast says
which program it would have started.

## For mod authors

How to add rows, claim an input or switch a setup from your own mod: [PROVIDERS.md](mods/goto/PROVIDERS.md).

## License

MIT
