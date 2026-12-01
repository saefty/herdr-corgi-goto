# Corgi · Go to

Jump to anything you already have open in Herdr. Type a few words of an agent's task, a repo name or a PR link, and ⌘⇧P takes you there before it opens anything new.

A ⌘⇧P box in the style of the command palette. You type or paste anything, and it finds what is already
open before it offers to open something new: agents, terminals, tabs and spaces, local git repos, GitHub
pull requests and repos, folders, URLs, layouts and app commands.

**What you see:** a popup 620 px wide and 408 px tall, 60 px from the top of the window, with the palette's look.
At the top is a 36 px search line (accent border, search icon, "Esc"). Below it are up to 10 rows of 32 px,
and the list scrolls. Each row has a glyph (agent status, program icon or kind icon), a title with the
fuzzy-matched letters in the accent color, a dim subtitle (where it is, or the text that matched), the
status ("needs you · 5m", "working", "idle · 2h") and on the right a key or tag chip. The selected row uses
the `selected` color.

**How it behaves:**
- Empty: open agents and spaces, the most urgent first (needs you, finished, working, then the latest).
- Text: open entries, ranked by a fuzzy title match plus token relevance. Tokens are lowercased, umlauts are
  folded, a light English/German stemmer runs, and word prefixes count. Fields are weighted title >
  keywords > text > folder. After the open entries come local repos (an "Already open" row if a space
  works there, else "Open <repo> as space"), repos known only remotely ("Clone"), provider items, layouts
  and commands.
- `owner/repo#12`, `repo#12`, `#12` (the shown space's repo) and PR URLs give "Already open" (an entry that
  mentions the PR, or a terminal on its branch), handler rows and "Open in browser · <title>".
- `owner/repo`, repo URLs and bare names give a local clone ("Open as space", with a duplicate guard:
  "Already open" first, "Open new anyway" below), else "Clone <owner/repo>", plus "Open in browser". If a bare name is
  unknown, it is looked up with `gh repo view` under the owners seen so far. The lookup is debounced and
  cached for a day.
- A path gives "Open as space", with the same duplicate guard; a path that is not a folder gives one row without an
  action, "There is no folder at this path." Any other URL gives "Open in browser".
- Text of 3+ characters also gives "Start agent: <text>" (subtitle: the agent and where). Four or more words, or
  `<space or repo>: text`, count as an instruction: the row comes right after what is open (else it is last), with
  "Start agent in a new worktree" below when the place is a local git checkout, and an open agent matching
  four fifths of the instruction's words (not the place's name) first as "Already open". The place: the named space, the space working in the
  named repo, a new space in that repo, else the shown space at the focused folder. Enter runs `tab.new {space,
  folder, name, argv, task}` (or `space.new`) through the context hook. The agent is the first installed one from
  `knownAgents()`; its argv gets the hook's `env` for the context. The worktree: `git worktree add -b
  agent/<kebab words, ≤ 40> ~/.herdr/worktrees/<repo>/agent-<words>`, then `space.new` there.
- Files: the files of the repo the focused terminal is in (its folder's nearest `.git` upward, read as files), from
  one `git ls-files -z --cached --others --exclude-standard` (at most 20,000; not for a space on another machine). Words
  in any order, each anywhere in the path: in the file's name in one piece counts most, then in its folders, then as
  letters in order (`gp main` → `git-panel/main.js`); a word with `/` is looked for in the whole path. `:12` (or
  `:12:5`) at the end is the line. At most 6 rows, after the other results, or right after what is open when the text
  reads like a file (a line suffix, a slash, a name with an extension). Among equal results a shorter path and a file
  opened lately win. Empty: the 3 files opened lately from here come after what is open. Enter: with Power Tools'
  File Editor installed (`mods/file-editor/mod.json` is there), the shared request `file-editor.open` `{tab, path, on:
  null, at, select?: {line, start: 0, end: 0}}` for the tab the box was opened from, then `pane.focus` on that tab's
  editor pane or `pane.split {direction: "right", mod: "file-editor", props: {tab}}`; else the editor the folder rows
  use (editor.js picks it by the file's kind, `openArgv` with `{file, line}`). The files opened lately are the shared
  `goto.files.recent` `{"<repo folder>": [path, newest first, ≤ 20]}`, written only when a file is opened.
- Back and forward (`history.js`): the shared `goto.history` `{back, forward, going}` holds entries `{space, tab,
  pane, terminal}`, at most 50 each way. A jump from the box (`focus()`, to another tab) is a visit of the tab it
  was opened from. The floating copy (its props are `{float: "goto"}`, or `placement()` is set: the `floating` block in the README) draws nothing, runs
  `goto.back` / `goto.forward` from `nextCommand()`, and reads `focused()` every 400 ms: when the tab changed, the
  tab left (with its last pane) is a visit, unless a step was going there (`going`). A visit of the same tab as the
  last entry updates it. A step drops entries of closed tabs and of the tab shown, then runs `space.select`,
  `tab.select` and `pane.focus` if the pane is still there. Empty box: "Back: <space> · <tab>" is the second row
  when there is somewhere to go back to (`withBack()`, after the sort), so Enter still goes to the most urgent entry.
- Hide names (`alias.js`): while the shared `names.hidden` is `true` (Power Tools' Hide Names sets the same key),
  `refresh()` works out what each row draws: every whole name (spaces' and repos' names as "project", machines,
  branches, named tabs, repo owners) in titles and subtitles becomes a made-up name, a pure function of the kind and
  the real string (`alias()`, FNV-1a over a few word lists). A title that is content (a session's, a file's, a
  command's) is replaced only when it is a name in whole. `main`, `master`, `develop`, `dev`, `staging`,
  `production`, `trunk`, `HEAD`, a branch's prefix, numbers and `~` stay. Matching, the input and every action use
  the real names; marked letters are dropped from a changed title. `render()` only reads the flag and, when it
  changed, asks for a refresh. "Hide names / Show names" (a command row) and `goto.hide-names` (the floating copy)
  set the flag to its opposite; the row is left out when `mods/hide-names/mod.json` (Power Tools) is installed.
  Without it, names hidden in an earlier run of Herdr are shown again (`namesBoot()`): while the flag is true, a copy
  asks once for this run's id (`sh -c 'echo $PPID'`, the app's process id) and keeps it in the shared `goto.boot`;
  another id there means Herdr started again, and the flag goes back to `false`. A toggle clears `goto.boot`.
- ↑/↓, PgUp/PgDn, Enter or a click runs the row, and Esc closes the box. A clone keeps the box open with
  "Cloning…".
- A repo found here and a typed path get a second row, "Open <name> in <Editor>" with the folder as its subtitle:
  IntelliJ IDEA for a Maven or Gradle project, else VS Code; a pick another mod keeps for the project (shared
  `editor.choice`) wins; an editor that is not installed is passed over, and without any the row is not there.
  A clone the cache lists but that is gone counts as not here. Installed editors and the folder are found by reading files, not by
  starting a process (a folder read as text fails with "Is a directory"; a missing path reads as null). Enter starts one program (`open -a <app>
  <folder>` on macOS) and the box says "Opening VS Code …" until it has returned.

**Built from:** `mods/goto/main.js` (view, data, actions), `match.js` (pure: parse, resolve, plug-ins,
ranking), `files.js` (pure: the file query, its ranking, the files opened lately, the repo of a folder), `history.js` (pure:
back and forward), `alias.js` (pure: the made-up names), `editor.js` (pure: the editors, which one a folder gets, the one program that opens it), `mod.json` (`overlay: {kind: "popup", at: "top", offset: 60, width: 620, height: 408}`), and a key
binding: `"cmd-shift-p": "mod.open:goto"`. It uses `spaces() panes() agents() commands() layouts() keys()
focused()`, `exec` for `find`, `git`, `gh` and `open` (`xdg-open` on Linux, by `window().platform`), and `readTextFile` for `.git/config`, for the installed
editors (each app's `Info.plist`, or the launchers on Linux) and for a folder's `.git` and build files. The cache is
`data/goto/cache.json` (repos found and gh lookups, bounded), and `data/goto/files.json` (the files of the last 3
repos, listed again when older than a minute, and while the box is open when something under the repo changes, at
most every 5 s). The config is `goto.config.json` in the app home.
Plug-ins are in PROVIDERS.md.

**Watch out:** the rows are computed off the render path (50 ms after a key, every 2 s, and when data
arrives), and lists are tokenized once. Ranking inside render gets interrupted on large setups. A docked
copy steals the keyboard, so `mod.json` must say `"place": "none"` before the folder first loads. Reading a folder
as text fails with "Not a regular file" in herdr-app 0.1.18 (EISDIR before): `isFolder` takes both. A closed box's
`watchFolder` resolves with `[]`: the file watch loop ends on an empty answer. Matching every file is a loop in
Herdr's slow script engine: keep it in `refresh()` and the list capped (20,000 files).

**Done when:** `herdr-app check mods/goto` passes, `node --test mods/goto/test_*.mjs` passes, and ⌘⇧P
opens the box under the tab bar. Typing a word from an agent's tab finds that agent, and Enter focuses it.

**Demo:** `demo/setup.sh` builds an invented setup in `demo/run` (ignored by git): a stand-in home with clones of
`acme/bookshelf` (with a few invented source files for the file rows), `acme/orbit-sync`, `acme/orbit-web` and
`acme/ledger` under `~/code`, its own herdr-core
(socket `/tmp/herdr-goto-demo/core.sock`), and a Herdr home with goto plus `demo/fixtures/goto-demo`. That provider
gives the agents titles and topics, claims PR links, and passes `control/query.txt` on as the shared
`goto.demo.query`. `demo/record.sh` opens a second window on it, fills it with stand-in agents (`fixtures/agent.sh`
reports a status with OSC 7501 and shows a fixed screen), takes whole-window shots into `demo/run/shots`, and quits.
`fixtures/bin/gh` answers the one PR lookup, so nothing goes to the network. `goto.demo.query` is goto's demo
hook: when it holds a string, the open box types it in and publishes its rows' titles as `goto.demo.rows`
`{query, titles}`; `goto.demo.pick` `{title}` then runs the first row whose title starts with it, as Enter would
(the herdr-corgi interplay suite uses both). Nothing sets them in normal use.

## Behavior to preserve

- The order of the rows: actions for what was typed (Already open, the duplicate guard's "Open new anyway", handler
  rows, "Open in browser", "Open … in <Editor>") first, then what is open, then local repos, clones, provider items
  and commands, then files (right after what is open when the text reads like a file), and "Start agent" last unless
  the text is an instruction. A new kind of row gets its own tier and never moves the others.
- Empty box: open agents and spaces, most urgent first (needs you, finished, working, then the latest), with "Back"
  second when there is somewhere to go back to (never preselected: Enter goes to the most urgent), then up to 3 files
  opened lately.
- Enter on a row of what is open focuses it (`pane.focus`, or `space.select` and `tab.select`) through the context
  hook when one listens in the layout; "goto.set" values are set first.
- Nothing is computed in `render()`: rows, ranking, file matching and hidden names happen in `refresh()` (50 ms after
  a key, every 2 s, when data arrives). `render()` reads `this.list` and the flags only.
- Processes: one `git remote get-url`, `knownAgents()`, the repo scan at most every 10 minutes, `gh` only for PR
  links and unknown repo names (debounced, cached a day), one `git ls-files` per repo at most once a minute (and on a
  change while open), and one program per pick. Editors, folders and repo roots are found by reading files.
  `herdr-app check` (`checking()`) starts none and writes nothing.
- Shared state is written only on a change or a pick: `goto.api` once, `goto.history` when the tab changes,
  `goto.files.recent` and `file-editor.open` when a file is opened, `names.hidden` from the toggle, and the demo keys
  only while a demo query is set.
- Hidden names change only what is drawn. The input, matching, ids, the duplicate guard and every action use the real
  names, and nothing about them is stored.
- Without a partner nothing is missing: without File Editor a file opens in the folder rows' editor, without the
  floating copy the Back row still works, without Power Tools' Hide Names Go to offers the toggle itself.
- The box stays open while a clone, an editor, a link or a worktree is being started ("Cloning …", "Opening …"),
  and only a failure is a toast. A home with `editor.dry-run` starts no editor.
- `mod.json` says `"place": "none"`: a docked copy would steal the keyboard. The floating copy (`placement()` set)
  draws nothing and computes no rows.
- The demo hooks `goto.demo.query`, `goto.demo.rows` and `goto.demo.pick` keep their shapes (the herdr-corgi interplay
  suite uses them).
