-- Configuration script applicable to TUI Neovim
--
-- Plugins which this init script does NOT use:
-- - Community-driven Vim: Neovim GUIs (e.g. Neovide) / MacVim
--   TUI lover does not need extra features of them.
-- - Pre-configured setup: SpaceVim, LazyVim, AstroNvim
--   They are friendly to non-vimer due to modularity but they harm Vim's
--   nature behaviors too much. (yet another IDE)
-- - File system explorer: NERDTree
--   Use netrw for simple job or GUI explorer for complicated jobs.
-- - Glyphs for developer: vim-devicons / lspkind.nvim
--   The icons are not intuitive and too small to read at a glance.
-- - Rich status line and tab line: vim-airline / lightline.vim / vim-flagship
--   Maybe necessary if you use multiple status lines and tab lines.
-- - Review tool: Diffview
--   Use vim's diff mode by running external merge tool (e.g., `git mergetool`).

-- Preserve eol setting for each file.
--
-- Editors have different setting for eol character ('\n')
-- By defaults Nvim adds eol but VS Code does not.
-- Do not check this annoying POSIX conformance.
--
-- See also: https://thoughtbot.com/blog/no-newline-at-end-of-file
vim.opt.fixendofline = false

-- Enable undo history.
vim.opt.undofile = true

-- Restore all cursor positions in previous editing session.
--   See restore-cursor from usr_05.txt.
vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Copy to system clipboard in visual mode with Ctrl+C.
vim.keymap.set("v", "<C-C>", '"+y', { silent = true })

-- Set clipboard to use the system clipboard ('unnamed').
-- Or set to 'unnamedplus' to sync with the system clipboard for all operations.
--
-- Note:
-- macOS and Windows work out of the box.
-- Linux requires external tools (e.g., xclip/xsel for X11, or wl-clipboard for Wayland).
-- See g:clipboard from provider.txt.
vim.opt.clipboard = "unnamed"

-- Do not influence to words typed before entering insert mode.
vim.opt.backspace = ""

-- Set indentation style.
-- Set to 0 to use the same value as &tabstop.
vim.opt.shiftwidth = 0

-- Automatically change the current working directory to the directory of the current file.
-- Note: When this option is on, some plugins may not work.
--vim.opt.autochdir = true




-- Load color scheme.
--   Screenshots: https://github.com/vim/colorschemes/wiki/Remake-sampler-%E2%80%94-256-colors
--vim.cmd.colorscheme('sorbet')
vim.cmd.colorscheme('murphy')

-- Set line numbers.
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 6

-- Set the sign column to automatically adjust its width based on the number of signs.
vim.opt.signcolumn = "auto:2-9"

-- Draw the fold column.
vim.opt.foldcolumn = "auto"

-- Enable updating the terminal title with the current file name.
vim.opt.title = true

-- Always show tab.
--   <n>gt: go to <n>-th tab.
--   g<Tab>: go to last accessed tab.
--   :tabs: List the tab pages and the windows they contain.
vim.opt.showtabline = 2

-- Enable highlighting cursor line and screen column.
vim.opt.cursorline = true
vim.opt.cursorcolumn = true
vim.opt.cursorlineopt = "both"

-- The cursor line will always be in the middle of the window.
vim.opt.scrolloff = 999

-- Enable List mode to show whitespaces.
vim.opt.list = true

-- Set threshold for reporting number of lines changed.
vim.opt.report = 0

-- Set the time of inactivity before triggering the CursorHold event.
vim.opt.updatetime = 300

vim.api.nvim_create_autocmd('BufEnter', {
  callback = function(ev)
    local root = vim.fs.root(ev.buf, '.git')
    local ok, lines = pcall(vim.fn.readfile, root and root .. '/.git/HEAD' or '', '', 1)
    vim.b[ev.buf].git_head = ok and lines[1]:gsub('^ref: ', '') or 'N/A'
  end,
})

vim.opt.statusline:prepend('(%{exists("b:git_head")?b:git_head:""}) ')
vim.opt.statusline:append(" %{&expandtab?'SPC':'TAB'}-%{&tabstop}")
vim.opt.statusline:append(" %y")
vim.opt.statusline:append(" [%{&fileencoding},%{&fileformat},%{&eol?'eol':'noeol'}]")

vim.diagnostic.config({ virtual_lines = { current_line = true } })



-- Install plugins by using built-in plugin manager.
--
-- Update plugins manually by executing :lua vim.pack.update() and :w.
-- Remove plugins by executing :lua vim.pack.del({...}).
--
-- Plugin list:
--   https://github.com/NixOS/nixpkgs/blob/master/pkgs/applications/editors/vim/plugins/vim-plugin-names
vim.pack.add({
  -- Language Server Protocol (LSP) configuration
  -- nvim >= 0.5.0 has built-in LSP client support.
  'https://github.com/neovim/nvim-lspconfig',

  -- Standalone linter which does not run node.js
  'https://github.com/mfussenegger/nvim-lint',

  -- Git wrapper
  'https://github.com/tpope/vim-fugitive',

  -- Version control system (VCS) diffs
  'https://github.com/airblade/vim-gitgutter',

  -- Hint mode
  'https://github.com/easymotion/vim-easymotion',

  -- Fuzzy finder
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',

  -- AI coding assistant
  --'https://github.com/github/copilot.vim',
  --'https://github.com/ggml-org/llama.vim',

  -- AI coding agent
  'https://github.com/coder/claudecode.nvim',
})
vim.pack.update(nil, { offline = true, target = 'lockfile', force = true })

require("claudecode").setup({
  -- Top-level aliases are supported and forwarded to terminal config
  git_repo_cwd = true,
})

--
-- --- Telescope ---------------------------------------------------------------
--

local builtin = require('telescope.builtin')
vim.keymap.set('n', 'gd', builtin.lsp_definitions)
vim.keymap.set('n', 'gr', builtin.lsp_references)
vim.keymap.set('n', 'gi', builtin.lsp_implementations)
vim.keymap.set('n', 'gy', builtin.lsp_type_definitions)
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

--
-- --- LSP ---------------------------------------------------------------------
--

-- Enable standalone linter
require('lint').linters_by_ft = {
  sh = { 'shellcheck' },
}
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost' }, {
  callback = function()
    require('lint').try_lint()
  end,
})

--vim.lsp.config('clangd', {
--...
--})

vim.lsp.enable({
  'lua_ls',
  'clangd',
  'rust_analyzer',
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local opts = { buffer = args.buf }

    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  end,
})

--
-- --- Hint mode ---------------------------------------------------------------
--

-- Move to word.
vim.keymap.set({ 'n', 'x', 'o' }, '<Leader>w', '<Plug>(easymotion-bd-w)', { remap = true })
vim.keymap.set('n', '<Leader>W', '<Plug>(easymotion-overwin-w)', { remap = true })

--
-- --- AI coding assistant -----------------------------------------------------
--

--vim.g.llama_config = {
--  -- llama-server router mode (multiple models)
--  endpoint_fim  = 'http://127.0.0.1:9931/infill',
--  --endpoint_inst = 'http://127.0.0.1:9931/v1/chat/completions',
--  model_fim     = 'ggml-org/Qwen2.5-Coder-1.5B-Q8_0-GGUF:Q8_0',
--  --model_fim     = 'ggml-org/Qwen3-Coder-30B-A3B-Instruct-Q8_0-GGUF:Q8_0',
--  --model_inst    = 'ggml-org/Qwen3-Coder-30B-A3B-Instruct-Q8_0-GGUF:Q8_0',
--
--  -- Keep <Tab> for indentation.
--  keymap_fim_accept_full = '<C-J>',
--  keymap_fim_accept_line = '<C-L>',
--}
