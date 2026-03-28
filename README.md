# ws-tools — Agent-Agnostic Workspace Manager for cmux

A set of shell scripts that create isolated git worktree workspaces inside cmux with a live diff viewer. Works with any coding agent or none at all.

## What it does

```
┌─────────────────────────────────────────────────────────────┐
│ cmux workspace: feature-auth                                │
├────────────────────────────┬────────────────────────────────┤
│                            │                                │
│   Terminal                 │   Browser (diffity)            │
│                            │                                │
│   ~/project/.trees/        │   GitHub-style diff view       │
│     feature-auth/          │   of uncommitted changes       │
│                            │                                │
│   $ claude                 │   ┌ src/auth.ts ──────────┐   │
│   > implement OAuth flow   │   │ - old code             │   │
│                            │   │ + new code              │   │
│                            │   └────────────────────────┘   │
│                            ├────────────────────────────────┤
│                            │   Utility terminal             │
│                            │   $ ws-edit cursor             │
│                            │   $ git log --oneline -5       │
│                            │   $ npm test                   │
├────────────────────────────┴────────────────────────────────┤
│ Agent runs in left pane. Utility pane for ws-edit, git, etc │
└─────────────────────────────────────────────────────────────┘
```

## Install

```bash
git clone <this-repo>
cd ws-tools
bash install.sh
```

Prerequisites:
- **cmux** — `brew install --cask manaflow-ai/cmux/cmux`
- **diffity** — `npm i -g diffity` (or script auto-falls back to npx)
- **VS Code / Cursor** — with CLI installed (`code` / `cursor` in PATH)

## Usage

### Start a workspace

```bash
cd ~/my-project          # go to any git repo
ws-start feature-auth    # creates worktree + diffity + browser pane
```

This:
1. Creates `~/my-project/.trees/feature-auth/` (git worktree from main)
2. Changes your terminal's cwd to that worktree
3. Starts diffity watching that worktree
4. Opens diffity in a cmux browser split pane

Now launch whatever agent you want:
```bash
claude            # Claude Code
codex             # OpenAI Codex
opencode          # OpenCode
aider             # Aider
gemini            # Gemini CLI
# or just code manually
```

As the agent (or you) changes files, the diff view updates automatically.

### Open an editor

From any pane in the same cmux workspace:

```bash
ws-edit            # opens VS Code
ws-edit cursor     # opens Cursor
ws-edit zed        # opens Zed
```

Each workspace opens its own editor window at its own worktree path.
10 workspaces = 10 separate editor windows, no confusion.

### Stop a workspace

```bash
ws-stop            # kills diffity, keeps worktree
ws-stop --remove   # kills diffity AND removes worktree
```

## Multiple parallel sessions

Each cmux workspace is fully isolated:

```
Workspace 1: feature-auth     → .trees/feature-auth/     → diffity :5391
Workspace 2: fix-payments     → .trees/fix-payments/     → diffity :5392
Workspace 3: refactor-api     → .trees/refactor-api/     → diffity :5393
```

- Different worktrees → agents don't interfere
- Different diffity ports → auto-assigned, no conflicts
- Different editor windows → `ws-edit` opens the right one
- cmux sidebar shows branch name per workspace

## Custom base branch

```bash
ws-start feature-x develop     # branch off 'develop' instead of 'main'
```

## How it works

- **No hooks, no agent coupling.** The scripts only set up infrastructure.
  Diffity watches the filesystem — it doesn't care who changes files.
- **No cmux plugins.** Uses only cmux CLI primitives (new-split, browser open).
- **Session state** stored in `.trees/<branch>/.ws-session` — a simple env file
  that `ws-edit` and `ws-stop` read to know what's running.

## Troubleshooting

**diffity port not detected:** The script waits up to 7.5 seconds for diffity to print its URL. If it times out, it falls back to port 5391. If that's wrong, check `cat /tmp/diffity-<branch>.*.log`.

**ws-edit says "no session found":** Make sure you're cd'd into the worktree directory. The command looks for `.ws-session` in the current directory and parents.

**Worktree already exists:** If the branch existed before, `ws-start` reuses the existing worktree directory instead of failing.
