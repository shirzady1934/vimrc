# My Vim Configuration

A structured `.vimrc` tuned for Go, Python, shell, Docker, and Kubernetes
work. vim-plug is the plugin manager; YouCompleteMe (with gopls) handles
completion; ALE handles linting on save and formatting on demand.

![Completion, docs and references](demo/gif/completion.gif)

---

## Features

### Plugin management
- [vim-plug](https://github.com/junegunn/vim-plug) — parallel installs,
  lazy-loading, and auto-bootstrap on first launch.
- Plugins grouped by purpose in `.vimrc`.
- Lazy-loaded: NERDTree (on command), ctrlp (on command), vim-go (only
  in Go buffers), vim-yaml + vim-kubernetes (only in YAML buffers).

### Navigation and UI
- NERDTree — file tree, auto-opens on bare `vim`.
- ctrlp — project-wide fuzzy file finder on `<C-p>`.
- vim-anyfold — indent-based folding for all filetypes.

![File tree, fuzzy finder and folding](demo/gif/navigation.gif)

### Completion and language intelligence
- YouCompleteMe with gopls LSP for Go.
- `<Tab>` / `<S-Tab>` cycle the completion menu.
- `<CR>` confirms the highlighted candidate or inserts newline.

### Linting and formatting (ALE)
Linters run on save; fixers run when you press `<leader>af`.

| Filetype | Linters | Fixers |
|---|---|---|
| Python | flake8 | black, isort |
| Go | gopls, staticcheck, govet | gofmt, goimports |
| Shell (sh / bash / zsh) | shellcheck | shfmt (`-i 4 -bn -ci`) |
| YAML | yamllint | trim whitespace |
| Kubernetes YAML | yamllint + kubeconform | — |
| Dockerfile | hadolint | — |

![Lint on save, then fix](demo/gif/lint.gif)

Files with `apiVersion:` and `kind:` are also checked against the Kubernetes
schemas, with errors shown on the offending line (schemas are downloaded, so
this needs network access):

![Kubernetes manifest validation](demo/gif/kubernetes.gif)

### Snippets
- UltiSnips + vim-snippets.
- Expand / jump: `<C-j>` forward, `<C-k>` back (Tab is reserved for completion).

![Expanding a snippet](demo/gif/snippets.gif)

### Editor quality of life
- 4-space indent, line numbers, UTF-8, ruler.
- 2-space indent auto-applied to YAML.
- `termguicolors` when supported.
- Resize splits with `Ctrl + Arrow keys`.
- Persistent undo, system clipboard, smart search.
- Statusline-based dashed window separators.

---

## Keybindings

Default `<leader>` is `<Space>`.

### Linting (all filetypes)
| Key | Action |
|---|---|
| `<leader>af` | `:ALEFix` — run the fixers for this filetype |

### Kubernetes (any `.yaml` / `.yml` buffer)
| Key | Action |
|---|---|
| `<leader>ka` | `kubectl apply -f %` |
| `<leader>kd` | `kubectl delete -f %` (asks first, showing the current context) |
| `<leader>kD` | `kubectl apply --dry-run=server -f %` |
| `<leader>kv` | `kubeconform -strict -summary %` |
| `<leader>ke` | `kubectl explain <word-under-cursor>` |

### Shell (`.sh` / `.bash`)
| Key | Action |
|---|---|
| `<leader>sr` | run script with bash |
| `<leader>sc` | `shellcheck %` |

### Go (`.go`)
| Key | Action |
|---|---|
| `gd` | go to definition (`vim-go`) |
| `gr` | find references |
| `K` | doc lookup (popup) |
| `<leader>rn` | rename symbol (asks for the new name) |
| `<C-d>` / `<C-u>` | scroll doc popup |

### Python (`.py`, via YCM)
| Key | Action |
|---|---|
| `gd` | `YcmCompleter GoTo` |
| `gr` | `YcmCompleter GoToReferences` |
| `K` | `YcmCompleter GetDoc` |
| `<leader>rn` | `YcmCompleter RefactorRename` (asks for the new name) |

### NERDTree (file tree)
| Key | Action |
|---|---|
| `<C-n>` | toggle the tree |
| `:NERDTree` | open the tree explicitly |

Auto-opens when you launch `vim` with no file argument, and Vim quits if NERDTree is the only window left.

### CtrlP (fuzzy finder)
| Key / command | Action |
|---|---|
| `<C-p>` / `:CtrlP` | fuzzy-find a file in the project |
| `<leader>b` / `:CtrlPBuffer` | fuzzy-find an open buffer |
| `:CtrlPMRU` | fuzzy-find a recently-used file |

Lazy-loaded — the plugin is only pulled in once you use one of those keys or commands.

### Folding (vim-anyfold)
| Key | Action |
|---|---|
| `za` | toggle fold under cursor |
| `zo` / `zc` | open / close fold |
| `zR` / `zM` | open / close all folds |

Indent-based folding is auto-activated per buffer, but skipped on files longer than 5,000 lines for performance. `foldlevel=99` keeps everything open by default.

### Git (tig-explorer)
| Key | Action |
|---|---|
| `<leader>gt` | `:TigOpenCurrentFile` — tig focused on the current file |
| `<leader>gp` | `:TigOpenProjectRootDir` — tig at the project root |
| `<leader>gs` | `:TigStatus` — tig status view |
| `<leader>gb` | `:TigBlame` — blame current file |
| `<leader>gg` | `:TigGrep` — git grep (prompts for pattern) |

Inside tig, pressing Enter on a file opens it back in Vim at the right line.

### Snippets (UltiSnips)
| Key | Action |
|---|---|
| `<C-j>` | expand snippet / jump to next placeholder |
| `<C-k>` | jump to previous placeholder |

Triggers are deliberately off `<Tab>` so they don't conflict with the completion menu.

### Splits / windows
| Key | Action |
|---|---|
| `<C-Up>` / `<C-Down>` | shrink / grow horizontal |
| `<C-Left>` / `<C-Right>` | shrink / grow vertical |

---

## Plugin list

| Category | Plugins | Lazy |
|---|---|---|
| UI / Navigation | preservim/nerdtree | on command |
|                 | ctrlpvim/ctrlp.vim | on command |
|                 | pseewald/vim-anyfold | eager |
| Completion / Linting | ycm-core/YouCompleteMe | eager |
|                      | dense-analysis/ale | eager |
| Languages | fatih/vim-go | `for: go` |
|           | stephpy/vim-yaml | `for: yaml` |
|           | andrewstuart/vim-kubernetes | `for: yaml` |
|           | ekalinin/Dockerfile.vim | eager |
| Git | iberianpig/tig-explorer.vim | eager |
|     | rbgrouleff/bclose.vim (dep) | eager |
| Snippets | SirVer/ultisnips, honza/vim-snippets | eager |

---

## Installation

```sh
git clone https://github.com/shirzady1934/vimrc ~/vimrc
cd ~/vimrc
./setup.sh
```

`setup.sh` installs Vim (with Python 3), build deps, vim-plug, all plugins,
YouCompleteMe (with Go / Rust / TS, optionally Java), and the external
tools listed below.

---

## External tools installed by setup.sh

| Tool | Purpose |
|---|---|
| `gopls`, `goimports`, `staticcheck` | Go LSP, formatter, linter |
| `flake8`, `black`, `isort` | Python linter / formatter / import sorter |
| `yamllint` | YAML linter |
| `kubeconform` | Fast K8s manifest validator |
| `hadolint` | Dockerfile linter |
| `shellcheck` | Shell script linter |
| `shfmt` | Shell script formatter |
| `tig` | Text-mode git interface used by tig-explorer.vim |
| OpenJDK 17+ (optional) | Enables YCM Java completer |

### Supported package managers

- Linux: `apt` (Debian/Ubuntu), `dnf` (Fedora/RHEL)
- macOS: `brew`

### PEP 668

On Ubuntu 24+ / Fedora 39+, system Python is externally managed.
`setup.sh` prefers `pipx` for CLI tools (`flake8`, `black`, `isort`,
`yamllint`) and falls back to `pip --user --break-system-packages`
when `pipx` isn't available.

---

## Notes

- Optimized for terminal Vim; works over SSH.
- The system clipboard needs a `+clipboard` build, or Vim 9.2 with
  `wl-clipboard` on Wayland (Fedora's terminal Vim has no `+clipboard`).
- Machine-local YouCompleteMe settings go in `~/.vim/ycm_global_extra_conf.py`;
  it is loaded only if it exists.
- The GIFs are recorded from this config: `demo/record.sh` regenerates them.
- ALE runs on save only — no flicker on every keystroke.
- YouCompleteMe diagnostics are off; ALE is the single source of truth
  for lint messages.
- The `colorscheme` is `desert` (built-in). Swap to taste.
