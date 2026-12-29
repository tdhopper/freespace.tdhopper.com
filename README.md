% Free Disk Space
% Tim Hopper
% 2018-08-30

![](prune.jpg)

__Use at your own risk.__

## Command Line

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

### [Conda](https://docs.conda.io/projects/conda/en/stable/commands/clean.html)

Deleting cached packages can break environments that use symlinks to them.

```bash
conda clean --all --dry-run
conda clean --all
```

### Git

#### Cleanup unnecessary files and optimize the local repository

```bash
git gc --aggressive --prune=now
```

### [Delete merged branches](https://git-scm.com/docs/git-branch)

Review branches merged into your integration branch (substitute `master` if needed); delete selected branches only.

```bash
git branch --merged main
git branch -d BRANCH_NAME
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

### Mac/Linux Cache Folder

```bash
rm -r ~/.cache
```

### uv

```bash
uv cache prune
```

### Yarn

```bash
# Yarn 1 (Classic)
yarn cache clean
# Modern Yarn: project cache and registry mirror
yarn cache clean --all
```

[Modern Yarn cache](https://yarnpkg.com/cli/cache/clean)

### [pip](https://pip.pypa.io/en/stable/cli/pip_cache/)

```bash
python -m pip cache info
python -m pip cache purge
```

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

### [Xcode](https://developer.apple.com/documentation/safari-developer-tools/adding-additional-simulators)

Remove devices whose runtime is unavailable (save any needed simulator data first).

```bash
xcrun simctl delete unavailable
```

Remove unused simulator runtimes from Xcode Settings > Components.

### [Playwright](https://playwright.dev/docs/browsers)

From a project with Playwright installed; reinstall its browser downloads when needed.

```bash
npx playwright install --list
npx playwright uninstall
```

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

## Utilities

* [CleanMyMac](https://macpaw.com/cleanmymac)
* [DaisyDisk](https://daisydiskapp.com)
* [ncdu](https://dev.yorhel.nl/ncdu/man): `ncdu -xrr "$HOME"` (read-only; stays on one filesystem).
* [Monolingual](https://ingmarstein.github.io/Monolingual/): "program for removing unnecessary language resources from macOS, in order to reclaim several hundred megabytes of disk space"

__Use at your own risk.__

([Pull request's welcome](https://github.com/tdhopper/freespace.tdhopper.com))
