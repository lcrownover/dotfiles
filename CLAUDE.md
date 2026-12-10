# CLAUDE.md

Do NOT read any files named like '*-secure-*.sh'.

## Principles

- Keep config as simple as possible. Prefer the tool's defaults; only add a setting when it changes something I actually want.
- Make the smallest change that solves the problem. Don't refactor, reorganize, or "clean up" nearby config unless asked.
- No new plugins, frameworks, or dependencies without asking first.
- Before adding a workaround, find the root cause. Explain what's actually causing a problem before changing things.
- Leave a short comment only when a line would otherwise look pointless or surprising (e.g. why a flag exists).

## Layout

- Each tool has its own top-level directory (`zsh/`, `rex/`, `ghostty/`, `herdr/`, `tmux/`, ...).
- zsh:
  - `zsh/zshenv` runs for every shell. Keep it minimal: PATH and `env.d/*.sh` only.
  - `zsh/zshrc` runs for interactive shells, then sources `zsh/zsh/rc.d/*.sh` in filename order (the number prefix sets load order).
  - `zsh/zsh/disabled/` holds files that are intentionally not loaded.
  - Keep shell startup fast: avoid adding commands that spawn subprocesses at startup.

## Gotchas

- Rex names tabs after the shell's cwd, so anything that briefly `cd`s during shell startup makes the tab name flicker. zinit hooks (`atinit`/`atload`) need the `nocd` ice for this reason.
