% Free Disk Space
% Tim Hopper
% 2018-08-30

![](prune.jpg)

__Use at your own risk.__

## AI Coding Agents

Coding agents accumulate transcripts, tool output, file snapshots, Git worktrees, and dependencies. Start by measuring which directories are large. The commands below work on macOS and Linux and only report sizes. They cover the usual local data directories; check your settings if you have moved them.

```bash
df -h "$HOME"
for dir in "${CODEX_HOME:-$HOME/.codex}" \
           "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" \
           "${GEMINI_CLI_HOME:-$HOME}/.gemini" \
           "${COPILOT_HOME:-$HOME/.copilot}" \
           "${XDG_DATA_HOME:-$HOME/.local/share}/opencode"; do
    if [ -d "$dir" ]; then
        du -h -d 1 "$dir" | sort -h
    fi
done
```

Worktrees often use more space than conversation history because each checkout can have its own `node_modules`, `.venv`, and build output. Distinguish reproducible files from work you want to keep. Close or stop affected agents (including background jobs), save important outputs, and back up anything you cannot recreate before deleting it. Session deletion can permanently remove conversations, checkpoints, and recovery information. Do not wipe an entire agent data directory: it may contain credentials, settings, skills, or ongoing work.

### OpenAI Codex

Codex normally keeps local data under `$CODEX_HOME` (`~/.codex` by default). Look for `worktrees/`, `sessions/`, `archived_sessions/`, and the log directory. Transcripts and databases are not disposable caches.

* **Worktrees:** In the desktop app, open Settings > Worktrees. Adjust the automatic cleanup limit (currently 15 managed worktrees by default). Archive finished chats to let Codex remove their managed worktrees. Codex saves a snapshot before automatic removal; commit or export important changes and ignored outputs first.
* **Sessions:** Archiving a chat hides its transcript; it does not erase it. To remove a saved local session you no longer need, use the session ID from the agent list and confirm the deletion. Check `codex delete --help` on your installed version. Use the in-app export command if you need a readable transcript. Deleting a parent session can also delete its subagent sessions.

```bash
codex agents
codex delete --help
# After identifying and backing up the session:
codex delete SESSION_UUID
```

For disposable non-interactive jobs that do not need to be resumed, use:

```bash
codex exec --ephemeral "Your task"
```

To bound the prompt history file, merge the following example into `~/.codex/config.toml` (or the configured Codex home). It limits `history.jsonl`, not the separate resumable sessions.

```toml
[history]
max_bytes = 10485760
```

See [Codex worktree cleanup](https://learn.chatgpt.com/docs/environments/git-worktrees#worktree-cleanup), [CLI commands](https://learn.chatgpt.com/docs/cli/reference), [configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference), and [non-interactive mode](https://learn.chatgpt.com/docs/non-interactive-mode).

### Claude Code

The default `~/.claude/projects/` contains conversation transcripts, including subagent transcripts, and project memory. `file-history/` stores checkpoints; `plugins/` contains installed extensions and their data. The `CLAUDE_CONFIG_DIR` environment variable can change these locations.

Claude Code normally expires old CLI transcripts after 30 days. To keep fewer days, merge a setting like this into your user `settings.json`. This permanently shortens your available session history; desktop and Cowork retention differ. Lowering the limit can also remove eligible old subagent and background worktrees.

```json
{
  "cleanupPeriodDays": 14
}
```

To remove an entire finished project's Claude state, including its memory, checkpoints, and project configuration, preview the deletion before proceeding. Replace the example path with the actual project directory. Versions before 2.1.288 that support project purging use `claude project purge` instead.

```bash
claude purge ~/work/finished-project --dry-run
# Only after reviewing the plan:
claude purge ~/work/finished-project
```

Use `/plugin` or `claude plugin uninstall` for unused plugins rather than deleting the plugin cache and install records by hand. For one-off scripts that don't need a resumable session:

```bash
claude -p --no-session-persistence "Your task"
```

Claude Code creates worktrees in each repository's `.claude/worktrees/`. Choose whether to keep the worktree when exiting; save ignored files first. See [Claude Code worktree cleanup](https://code.claude.com/docs/en/worktrees#clean-up-worktrees).

See [Claude Code's data directory and purge command](https://code.claude.com/docs/en/claude-directory), [session management](https://code.claude.com/docs/en/sessions), and [plugin management](https://code.claude.com/docs/en/plugins/install).

### Gemini CLI

Gemini stores local chats under `~/.gemini/tmp/<project_hash>/chats/` along with other session artifacts under the project's temporary data directory. From the relevant project, list sessions and delete a particular unwanted session by ID.

```bash
gemini --list-sessions
gemini --delete-session SESSION_ID
```

Gemini CLI has a 30-day retention default. Change `general.sessionRetention.maxAge` in `/settings` or `~/.gemini/settings.json` to a shorter period if you are comfortable losing old chats and their associated files. See [session management](https://geminicli.com/docs/cli/session-management/).

### GitHub Copilot CLI

In an interactive Copilot CLI session, check local storage and preview deletion of sessions older than 30 days. Named sessions are excluded from this prune by default. Remove `--dry-run` only after reviewing the candidates.

```text
/session cleanup
/session prune --older-than 30 --dry-run
```

`/session delete SESSION-ID` can delete an individual session. The age-based prune affects local sessions, not their synced copies. Use the commands instead of removing `~/.copilot/session-state/` directly so the session index stays consistent. See [Copilot session data](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/chronicle).

### OpenCode

OpenCode stores local state under `~/.local/share/opencode/` by default (or your XDG data directory). Use its session commands; the database can also contain credentials. Export important sessions locally first. Deleting a session also deletes its child sessions.

```bash
opencode session list
opencode session delete SESSION_ID
```

See [OpenCode session commands](https://opencode.ai/docs/cli/commands#session) and [database location](https://opencode.ai/docs/cli/providers/).

### Git worktrees

For worktrees you manage yourself, run these commands from the main repository, substituting an actual worktree path. Check for uncommitted changes, untracked and ignored files, and commits that have not been saved on a branch or pushed. Stop any agent using the worktree.

```bash
git worktree list
git -C /path/to/worktree status --short --ignored
git -C /path/to/worktree branch -a --contains HEAD
du -sh /path/to/worktree
# Only after saving any work and outputs you need:
git worktree remove /path/to/worktree
```

Avoid `--force`. Use the agent's own cleanup for its managed worktrees. `git worktree prune` removes obsolete Git bookkeeping for missing worktrees rather than deleting existing checkouts; preview it with `git worktree prune --dry-run --verbose`. See [git-worktree](https://git-scm.com/docs/git-worktree).

### Shared package caches and build output

Agents often download development dependencies in each checkout. For a project you intend to keep, use its package manager to clean its own cache and rebuildable artifacts. List ignored files with `git clean -ndX` (a deletion preview, not a size report). Use `du -sh` on individual directories to measure them; ignored files can include local configuration and data. An offline cache may be useful when you cannot download the packages again.

```bash
uv cache dir
uv cache prune
npm cache verify
```

To reclaim more npm cache space, `npm cache clean --force` removes the download cache and requires future downloads. See [uv cache](https://docs.astral.sh/uv/concepts/cache/) and [npm cache](https://docs.npmjs.com/cli/commands/npm-cache/).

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
