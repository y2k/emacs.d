# macOS Terminal Clipboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Copy and paste macOS clipboard text with `Ctrl+C` and `Ctrl+V` without changing ordinary Emacs kills and yanks.

**Architecture:** Load a small `macos-clipboard.el` from `init.el` after CUA on macOS. Adapt only the CUA copy-timeout and paste bindings, dispatch by frame type, and call the native tools only inside the two explicit clipboard commands.

**Tech Stack:** Emacs Lisp, CUA, ERT, `pbcopy`, `pbpaste`.

**Spec:** `docs/superpowers/specs/2026-11-24-macos-terminal-clipboard-design.md`

## Global Constraints

- Emacs 29+, no packages or terminal configuration changes.
- Other platforms and graphical frames keep their current bindings.
- `Ctrl+K`, `Ctrl+Y`, and `M-w` keep their current behavior.

## Review Focus

- UTF-8 and trailing newlines are copied and pasted verbatim.
- Empty clipboard output or a nonzero `pbpaste` status does not delete the selection.
- A preceding kill does not get appended to the text sent to `pbcopy`.
- A TRAMP buffer still uses the local macOS clipboard.
- The bare `Ctrl+C` prefix remains intact without an Emacs selection.

---

### Task 1: Add explicit clipboard commands

**Files:** Modify `init.el` after `(cua-mode 1)`; create `macos-clipboard.el` and `test/macos-clipboard-test.el`.

**Interfaces:** Interactive `macos-clipboard-copy ()` and `macos-clipboard-paste ()`; use no persistent changes to `interprogram-cut-function` or `interprogram-paste-function`.

- [ ] **Write failing ERT tests.** Stub `call-process-region` and `call-process`, not the editing commands. Use actual CUA maps and these assertions:

  | Test | Input and assertions |
  |---|---|
  | `macos-clipboard-copy-region` | Select `"Привет 🧪\n"` with `last-command` set to `kill-region` and a nonempty kill ring. Assert that `pbcopy` receives exactly `"Привет 🧪\n"` as UTF-8 and the kill ring head is the same text. Start from a TRAMP `default-directory` and assert the process runs with a local `default-directory`. |
  | `macos-clipboard-paste-replaces-region` | Select `"old"` in `"before old after"` and have `pbpaste` return `"Привет 🧪\n"` successfully. Assert buffer text is `"before Привет 🧪\n after"` and the kill ring is unchanged. |
  | `macos-clipboard-paste-preserves-region-on-empty-or-error` | Start with `"old"` selected. For empty success and for nonzero exit, assert no buffer change; expect a `user-error` on nonzero exit. |
  | `macos-clipboard-cua-bindings` | In a terminal frame, assert `C-v` resolves to `macos-clipboard-paste`, the CUA `[C-c timeout]` copy resolves to `macos-clipboard-copy` with an active mark and no competing prefix handler, and bare `C-c` without a mark still resolves to a keymap. In a simulated graphical frame, assert normal CUA copy and paste remain; in both cases check `C-k`, `C-y` and `M-w` remain the normal commands. |

- [ ] **Run the tests red.** Run `emacs -Q --batch -l test/macos-clipboard-test.el -f ert-run-tests-batch-and-exit`; expect missing clipboard functions or bindings. Load the module from the tests only if present so absence is reported as test failures.

- [ ] **Implement the commands and bindings.** Copy via the existing CUA region command with `interprogram-cut-function` bound only for that invocation, preventing append to the preceding kill. Paste by reading and validating `pbpaste` output before editing; perform a nonempty insert or selection replacement atomically. Use absolute executable paths, UTF-8, and a local working directory. Use CUA's existing `C-c <timeout>` and `C-v` entries and preserve their original targets on graphical frames; leave the prefix handler untouched.

- [ ] **Run the tests green and check startup.** Run the same ERT command and `git diff --check`; expect zero failures. Load `init.el` in a disposable Emacs invocation and verify the bindings without copying to the user's clipboard.

- [ ] **Show the diff.** Report the two shortcuts and whether the physical macOS clipboard was tested. Do not commit the implementation unless asked.
