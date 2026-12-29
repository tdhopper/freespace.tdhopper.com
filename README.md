% Free Disk Space
% Tim Hopper
% 2018-08-30

![](prune.jpg)

__Use at your own risk.__

## AI Coding Agents

**Inspect first; stop affected agents and back up work/history before deleting.** Run commands individually; replace example paths and IDs.

```bash
for d in ~/.codex ~/.claude ~/.gemini ~/.copilot ~/.local/share/opencode; do
    [ -d "$d" ] && du -hd 1 "$d"
done | sort -h
```

### Codex

[Manage worktrees](https://learn.chatgpt.com/docs/environments/git-worktrees#worktree-cleanup) in Settings > Worktrees; archive finished chats to reclaim their worktrees. Archiving retains transcripts.

```bash
codex agents
codex delete SESSION_UUID  # deletes session and descendant history
codex exec --ephemeral "Your task"  # no resumable session
```

[CLI reference](https://learn.chatgpt.com/docs/cli/reference)

### Claude Code

[Set `cleanupPeriodDays`](https://code.claude.com/docs/en/claude-directory) in `~/.claude/settings.json` (default: 30). Project purge removes memory, checkpoints, and local project configuration. Use [2.1.353 or newer](https://code.claude.com/docs/en/changelog) to avoid a deletion bug.

```bash
claude purge ~/work/finished-project --dry-run
# After reviewing:
claude purge ~/work/finished-project
claude -p --no-session-persistence "Your task"
```

Claude-managed worktrees live in each repo's `.claude/worktrees/`. [Delete finished background sessions](https://code.claude.com/docs/en/agent-view) to remove their managed worktrees. Uninstall unused plugins with `/plugin`.

### Gemini CLI

From the project directory:

```bash
gemini --list-sessions
gemini --delete-session SESSION_ID
```

[Session retention settings](https://geminicli.com/docs/cli/session-management/)

### GitHub Copilot CLI

Inside Copilot (remove `--dry-run` only after review):

```text
/session cleanup
/session prune --older-than 30 --dry-run
```

[Session management](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/chronicle)

### OpenCode

```bash
opencode session list
opencode session delete SESSION_ID
```

[Session commands](https://opencode.ai/docs/cli/commands#session). Deleting a session also deletes its child sessions.

### Git worktrees

For manually managed worktrees. Save unpushed commits, uncommitted changes, and ignored files first.

```bash
git worktree list
git -C /path/to/worktree status --short --ignored
git -C /path/to/worktree branch -a --contains HEAD
git worktree remove /path/to/worktree
```

[Git worktree docs](https://git-scm.com/docs/git-worktree). Use the agent's own cleanup for managed worktrees.

## Command Line

### Docker

```bash
docker system prune --all
```

### Conda

```bash
conda clean --all
```

### Git

#### Cleanup unnecessary files and optimize the local repository

Use normal garbage collection after saving work you need. Avoid immediate pruning of unreachable objects, especially while agents or other Git processes are active.

```bash
git gc
```

### Deleted merged branches (except for `master`, `main`, `develop` or `dev`)

```bash
git branch --merged | egrep -v "(^\*|master|main|develop|dev)" | xargs git branch -d
```

### Homebrew

```bash
brew cleanup -s
```

### apt-get / aptitude

```bash
apt-get clean
# or
apt clean
# or
aptitude clean
```

### Mac/Linux Cache Folder

Inspect cache sizes first. Use the owning application's cleanup command when available; some caches contain data you may need offline.

```bash
du -h -d 1 "${XDG_CACHE_HOME:-$HOME/.cache}" | sort -h
# macOS:
du -h -d 1 "$HOME/Library/Caches" | sort -h
```

### uv

```bash
uv cache prune
```

### Yarn

```bash
yarn cache clean
```

## Utilities

* [CleanMyMac](https://macpaw.com/cleanmymac)
* [DaisyDisk](https://daisydiskapp.com)
* [Monolingual](https://ingmarstein.github.io/Monolingual/): "program for removing unnecessary language resources from macOS, in order to reclaim several hundred megabytes of disk space"

__Use at your own risk.__

([Pull request's welcome](https://github.com/tdhopper/freespace.tdhopper.com))
