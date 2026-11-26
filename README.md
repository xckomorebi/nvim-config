# Modern Neovim Configuration

A feature-rich, modular Neovim configuration written in Lua, with Claude Code integration, native LSP support, and modern plugins.

## Features

- **Fast startup** with lazy-loading via [lazy.nvim](https://github.com/folke/lazy.nvim)
- **AI Integration** with Claude Code (claudecode.nvim)
- **LSP Support** for Go, Python, Lua, C/C++, Rust, TypeScript/JavaScript, and JSON
- **Beautiful UI** with the Sonokai theme, lualine, and noice.nvim
- **Fuzzy Finding** with Telescope and git-aware file search
- **File Explorer** with nvim-tree
- **Session Management** with auto-session
- **Auto-completion** with nvim-cmp and LuaSnip
- **Test Runner** with neotest (Go adapter configured)
- **Syntax Highlighting** with Treesitter
- **Terminal Integration** with toggleterm
- **Git Integration** with vgit and vim-fugitive

## Requirements

- Neovim >= 0.11 (uses the native `vim.lsp.enable()` API)
- Git
- A Nerd Font (for icons)
- [ripgrep](https://github.com/BurntSushi/ripgrep) (for Telescope live grep)
- `fd` (used by Treesitter)
- `jq` (for the `:FormatJSON` command)
- Language servers (install as needed, using your system package manager):
  - `gopls` (Go)
  - `ty` (Python)
  - `lua-language-server` (Lua)
  - `clangd` (C/C++)
  - `rust-analyzer` (Rust)
  - `typescript-language-server` (TypeScript/JavaScript)
  - `vscode-json-language-server` (JSON)

## Installation

1. **Backup your existing configuration** (if any):
   ```bash
   mv ~/.config/nvim ~/.config/nvim.backup
   ```

2. **Clone this repository**:
   ```bash
   git clone <repository-url> ~/.config/nvim
   ```

3. **Start Neovim**:
   ```bash
   nvim
   ```

4. **Install plugins**:
   - Plugins will automatically install on first launch
   - Or manually run `:Lazy sync`

5. **Install language servers**:
   - Install the servers listed above using your system package manager
   - LSP servers are enabled by name in `lua/lsp/init.lua`

## Key Mappings

### Leader Keys
- **Global Leader**: `Space`
- **Local Leader**: `\`

### Core Mappings

| Mode | Mapping | Description |
|------|---------|-------------|
| Normal | `<C-->` / `<C-_>` | Go to previous location |
| Normal | `<A-F>` | Format code |
| Normal | `<A-O>` | Organize imports |
| Normal | `<leader>tu` | Toggle Sonokai background transparency |
| Terminal | `<C-q>` | Exit terminal mode |
| Terminal | `<C-w>` + `h/j/k/l` | Navigate windows from terminal mode |

### Plugin-Specific Mappings

#### Claude Code (AI Assistant)
| Mapping | Mode | Description |
|---------|------|-------------|
| `<leader>aa` | n | Toggle Claude Code terminal |
| `<leader>af` | n | Focus Claude Code terminal |
| `<leader>at` | v | Send visual selection to Claude |

#### Telescope (Fuzzy Finder)
| Mapping | Description |
|---------|-------------|
| `<leader>fp` | Find files (uses `git_files` inside a git repo) |
| `<leader>fP` | Find files (always `find_files`) |
| `<leader>fg` | Live grep (via live-grep-args) |
| `<leader>fs` | Git status |
| `<leader>fb` | Buffers |
| `<leader>fd` | Diagnostics |
| `<leader>fk` | Keymaps |
| `<leader>fh` | Help tags |
| `<leader>fc` | Commands |
| `<C-]>` | LSP definitions |
| `grr` / `gri` / `grt` | LSP references / implementations / type definitions |
| `gO` | LSP document symbols |

#### File Explorer
| Mapping | Description |
|---------|-------------|
| `<leader>b` | Toggle nvim-tree |
| `<leader>r` | Reveal current file in nvim-tree |

#### Tests (neotest)
| Mapping | Description |
|---------|-------------|
| `<leader>tt` | Run nearest test |
| `<leader>tf` | Run test file |
| `<leader>ts` | Toggle test summary |
| `<leader>to` | Open test output |
| `<leader>tO` | Toggle output panel |
| `<leader>tS` | Stop tests |
| `<leader>td` | Debug nearest test |

## Plugin List

### AI & Completion
- **claudecode.nvim** - Claude Code integration
- **nvim-cmp** - Auto-completion engine (LSP, snippets, buffer, path, env, cmdline sources)
- **LuaSnip** - Snippet engine
- **lsp-zero.nvim** - Used for its `cmp_action()` helpers only; LSP itself is configured natively

### LSP & Syntax
- **Native LSP** - Configured with `vim.lsp.enable()` in `lua/lsp/init.lua`
- **nvim-treesitter** - Syntax highlighting and parsing
- **treesitter-context** - Show code context at the top

### UI & Appearance
- **sonokai** - Color scheme (with tokyonight as an alternative)
- **lualine.nvim** - Status line
- **noice.nvim** - Enhanced UI for messages and cmdline
- **nvim-notify** - Notification backend for noice
- **nvim-tree.lua** - File explorer
- **which-key.nvim** - Show available keybindings

### Navigation & Search
- **telescope.nvim** - Fuzzy finder
- **telescope-live-grep-args.nvim** - Live grep with arguments

### Git Integration
- **vgit.nvim** - Inline git diff, blame, and conflict views
- **vim-fugitive** - Git commands

### Testing
- **neotest** - Test runner UI
- **neotest-go** - Go adapter

### Utilities
- **auto-session** - Session management
- **toggleterm.nvim** - Terminal management
- **render-markdown.nvim** - In-buffer markdown rendering
- **vim-surround** - Surround text objects
- **nvim-autopairs** - Auto-close brackets

## Project Structure

```
~/.config/nvim/
├── init.lua                    # Entry point
├── lazy-lock.json              # Plugin version lock file
├── lua/
│   ├── config/
│   │   ├── lazy.lua           # Plugin manager setup
│   │   ├── opts.lua           # Neovim options
│   │   ├── remap.lua          # Key mappings
│   │   ├── autocmd.lua        # Auto-commands and LSP formatting
│   │   ├── commands.lua       # Custom commands
│   │   └── vscode.lua         # VSCode-Neovim config
│   ├── plugins/               # Plugin configurations (one file per plugin)
│   │   ├── claude.lua         # Claude Code assistant
│   │   ├── cmp.lua            # Completion
│   │   ├── telescope.lua      # Fuzzy finder
│   │   ├── treesitter.lua     # Syntax highlighting
│   │   └── ...
│   └── lsp/                   # LSP configurations
│       ├── init.lua           # LSP setup and enable list
│       ├── gopls.lua          # Go
│       ├── ty.lua             # Python
│       ├── luals.lua          # Lua
│       ├── clangd.lua         # C/C++
│       ├── rust.lua           # Rust
│       ├── tsserver.lua       # TypeScript/JavaScript
│       └── jsonls.lua         # JSON
├── ftplugin/                  # File type specific settings
│   ├── go.lua                 # Go settings
│   ├── gomod.lua              # go.mod settings
│   ├── javascript.lua         # JavaScript settings
│   └── json.lua               # JSON settings
├── ftdetect/                  # File type detection
│   ├── dockerfile.lua
│   ├── gitignore.lua
│   └── json.lua
└── snippets/                  # Personal Lua snippets (gitignored)
```

## Language Support

### Go
- **LSP**: gopls
- **Features**: Auto-formatting and organize-imports on save
- **Settings**: Tab indentation, custom listchars

### Python
- **LSP**: ty
- **Features**: Diagnostics and completion
- **Settings**: Uses `.venv` in the project root, otherwise falls back to the pyenv global interpreter

### Lua
- **LSP**: lua-language-server
- **Features**: Neovim API support, diagnostics

### C/C++
- **LSP**: clangd
- **Features**: Code navigation, completion

### Rust
- **LSP**: rust-analyzer
- **Features**: Diagnostics (clippy as the checker)

### TypeScript / JavaScript
- **LSP**: typescript-language-server
- **Features**: Inlay hints for parameters, variables, and return types
- **Settings**: 2-space indentation

### JSON
- **LSP**: vscode-json-language-server
- **Features**: Schema validation, formatting
- **Settings**: Indent size is auto-detected from the file, defaulting to 2 spaces

## Custom Commands

| Command | Description |
|---------|-------------|
| `:ToggleSonokaiTransparency` | Toggle the Sonokai transparent background |
| `:FormatJSON [cmd]` | Format JSON in the current line or visual range with `jq` (or a custom command) |
| `:RestartLsp` | Restart all LSP clients attached to the current buffer |
| `:DeleteAllOtherBuffers` | Close all buffers except the current one |

## Customization

### Adding a New Plugin

1. Create a new file in `lua/plugins/`:
   ```lua
   -- lua/plugins/my-plugin.lua
   return {
       "author/plugin-name",
       opts = {},
       config = function()
           -- Plugin configuration
       end
   }
   ```

2. Restart Neovim or run `:Lazy sync`

### Adding LSP Support

1. Create a configuration file in `lua/lsp/`:
   ```lua
   -- lua/lsp/my-lsp.lua
   vim.lsp.config("my-lsp", {
       cmd = { "my-lsp", "--stdio" },
       filetypes = { "myfiletype" },
       root_markers = { ".git" },
   })
   ```

2. Require it and add the server to the enabled list in `lua/lsp/init.lua`:
   ```lua
   require("lsp.my-lsp")

   vim.lsp.enable({
       "gopls",
       "ty",
       -- ... other LSPs
       "my-lsp",
   })
   ```

### Modifying Key Mappings

- **Core mappings**: Edit `lua/config/remap.lua`
- **Plugin mappings**: Edit the respective plugin file in `lua/plugins/`

### Changing Theme

Edit `lua/plugins/theme.lua` to change the color scheme.

## Notes

- Treesitter is disabled for files larger than 100KB for performance
- VSCode-specific configuration is available when using vscode-neovim
- Sessions automatically save/restore per directory with nvim-tree closed
- Auto-formatting is enabled for Go files on save
- `autoread` polls every second, so external file changes are picked up automatically
- The clipboard is set to `unnamedplus`, so yanks and pastes use the system clipboard
- Diagnostics open in a floating window on `CursorHold`
- `snippets/` is gitignored and holds personal/local snippets

## Troubleshooting

### Plugins not loading
```vim
:Lazy sync
:Lazy clean
```

### LSP not working
1. Check if the language server is installed and on your `PATH`
2. Check LSP status: `:checkhealth vim.lsp`
3. View LSP logs: `:lua vim.cmd.edit(vim.lsp.get_log_path())`
4. Restart attached clients: `:RestartLsp`

### Performance issues
- Check startup time: `nvim --startuptime startup.log`
- Profile plugins: `:Lazy profile`

## License

This configuration is provided as-is for personal use.

## Acknowledgments

Built with:
- [lazy.nvim](https://github.com/folke/lazy.nvim) by folke
- Native [Neovim LSP](https://neovim.io/doc/user/lsp.html) configuration
- And many other amazing plugin authors!
