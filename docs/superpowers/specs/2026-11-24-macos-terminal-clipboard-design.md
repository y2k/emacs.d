# macOS terminal clipboard

Give terminal Emacs on macOS explicit text copy and paste commands on the existing CUA shortcuts. Keep the configuration compatible with Emacs 29+ and leave Rex and GUI Emacs unchanged.

## Approaches

- Global `xclip-mode` would also publish ordinary kills (such as `Ctrl+K`) to the system clipboard.
- GUI Emacs provides native shortcuts but moves editing out of Rex.
- **Chosen:** call the macOS utilities only for `Ctrl+C` and `Ctrl+V` in terminal Emacs. No packages or terminal configuration changes.

## Behavior

- `Ctrl+C` copies the Emacs selection to the system clipboard through `/usr/bin/pbcopy`, retaining the normal CUA copy in the kill ring. Without a selection it remains a prefix; keep CUA's existing prefix handling.
- `Ctrl+V` pastes plain text through `/usr/bin/pbpaste` and replaces an active selection. Empty clipboard output or a failed read must not delete any text.
- `Ctrl+K`, `Ctrl+Y`, and `M-w` keep their current behavior. Other platforms and graphical frames keep their current bindings.
