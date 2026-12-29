% Free Disk Space
% Tim Hopper
% 2018-08-30

__Use at your own risk.__

<span id="command-line"></span>

## Inspect disk usage

### Mac/Linux Cache Folder

Inspect cache sizes first. Use the owning application's cleanup command when available; some caches contain data you may need offline.

```bash
du -h -d 1 "${XDG_CACHE_HOME:-$HOME/.cache}" | sort -h
# macOS:
du -h -d 1 "$HOME/Library/Caches" | sort -h
```

### Utilities

* [CleanMyMac](https://macpaw.com/cleanmymac)
* [DaisyDisk](https://daisydiskapp.com)
* [ncdu](https://dev.yorhel.nl/ncdu/man): `ncdu -xrr "$HOME"` (read-only; stays on one filesystem).
* [Monolingual](https://ingmarstein.github.io/Monolingual/): "program for removing unnecessary language resources from macOS, in order to reclaim several hundred megabytes of disk space"

## Git and worktrees

### Git

#### Cleanup unnecessary files and optimize the local repository

Use normal garbage collection after saving work you need. Avoid immediate pruning of unreachable objects, especially while agents or other Git processes are active.

```bash
git gc
```

### [Delete merged branches](https://git-scm.com/docs/git-branch)

Review branches merged into your integration branch (substitute `master` if needed); delete selected branches only.

```bash
git branch --merged main
git branch -d BRANCH_NAME
```

### Git worktrees

For manually managed worktrees. Save unpushed commits, uncommitted changes, and ignored files first.

```bash
git worktree list
git -C /path/to/worktree status --short --ignored
git -C /path/to/worktree branch -a --contains HEAD
git worktree remove /path/to/worktree
```

[Git worktree docs](https://git-scm.com/docs/git-worktree). Use the agent's own cleanup for managed worktrees.

## AI agents and model caches {#ai-coding-agents}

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

### [Hugging Face](https://huggingface.co/docs/huggingface_hub/en/guides/manage-cache)

Prune unreferenced revisions; keep any pinned revisions needed offline.

```bash
hf cache ls
hf cache prune --dry-run
hf cache prune
```

### [Ollama](https://docs.ollama.com/cli)

Remove a selected model; back up custom models first.

```bash
ollama ls
ollama rm MODEL_NAME
```

## Package managers and build tools

### [Conda](https://docs.conda.io/projects/conda/en/stable/commands/clean.html)

Deleting cached packages can break environments that use symlinks to them.

```bash
conda clean --all --dry-run
conda clean --all
```

### uv

```bash
uv cache prune
```

### [pip](https://pip.pypa.io/en/stable/cli/pip_cache/)

```bash
python -m pip cache info
python -m pip cache purge
```

### Yarn

```bash
# Yarn 1 (Classic)
yarn cache clean
# Modern Yarn: project cache and registry mirror
yarn cache clean --all
```

[Modern Yarn cache](https://yarnpkg.com/cli/cache/clean)

### [npm](https://docs.npmjs.com/cli/cache/)

```bash
npm cache verify
```

### [pnpm](https://pnpm.io/cli/store)

```bash
pnpm store prune
```

### [Cargo](https://doc.rust-lang.org/cargo/commands/cargo-clean.html)

From the project directory (removes generated build artifacts):

```bash
cargo clean --dry-run
cargo clean
```

### [Go](https://pkg.go.dev/cmd/go#hdr-Remove_object_files_and_cached_files)

Clear build and downloaded module caches (requires future downloads).

```bash
go clean -cache -modcache
```

### [Playwright](https://playwright.dev/docs/browsers)

From a project with Playwright installed; reinstall its browser downloads when needed.

```bash
npx playwright install --list
npx playwright uninstall
```

## Containers and operating systems

### Docker

[Inspect](https://docs.docker.com/reference/cli/docker/system/df/) before removing stopped containers and unused images.

```bash
docker system df -v
docker system prune --all
```

#### [Build cache](https://docs.docker.com/reference/cli/docker/buildx/prune)

```bash
docker buildx du
docker buildx prune
```

### [Homebrew](https://docs.brew.sh/Manpage)

```bash
brew cleanup -s -n
brew cleanup -s
```

### apt-get / aptitude

Use `sudo` if needed.

```bash
apt-get clean
# or
apt clean
# or
aptitude clean
```

### [Xcode](https://developer.apple.com/documentation/safari-developer-tools/adding-additional-simulators)

Remove devices whose runtime is unavailable (save any needed simulator data first).

```bash
xcrun simctl delete unavailable
```

Remove unused simulator runtimes from Xcode Settings > Components.

![](prune.jpg){width=320px}

__Use at your own risk.__

([Pull requests welcome](https://github.com/tdhopper/freespace.tdhopper.com))
