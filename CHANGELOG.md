# Changelog

## 0.4.0 (2026-12-01)

### Features

- files: find the repo's files in Go to and open them at a line
- history: go back and forward through the tabs Go to jumped from
- names: draw made-up names in Go to while names.hidden is set

### Fixes

- history: keep Enter on the most urgent entry in the empty box
- history: know the floating copy while Herdr starts
- names: show the names again when Herdr starts

### Other

- docs(readme): screenshots again, with the row that opens a folder in the editor
- docs(providers): goto.api exists only after the first open, never wait for it
- docs: add contributing guide, agent guide and PR template
- docs(github): add issue forms for bugs and ideas
- docs(recipe): list the behavior Go to must keep
- Merge branch 'feat/files-history'
- docs(agents): read Behavior to preserve first, keep gh logged out in test windows

## 0.3.1 (2026-11-15)

### Fixes

- editor: find IntelliJ from the Snap store by its launcher names

## 0.3.0 (2026-11-15)

### Features

- rows: open a repo or a folder in your editor
- rows: a file editor.dry-run in the Herdr home starts no editor
- check: herdr-app check starts no process and writes no cache

### Fixes

- rows: find the installed editors without knowing the platform
- rows: offer "Open … in <Editor>" only for a folder that exists
- rows: a path that is no folder opens nothing
- rows: open a link with xdg-open on Linux, and say when it fails

### Other

- chore(editor): take editor.js as pr-review has it

## 0.2.0 (2026-11-11)

### Features

- ui: explain controls with hover texts and accessibility labels

### Other

- docs: name it as part of Corgi
- docs: use the GitHub link for agent installs

## 0.1.0 — initial release

- First tagged release.
