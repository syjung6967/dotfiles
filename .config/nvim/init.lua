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

-- vim.o and vim.opt are different (vim.opt is not an alias)
-- vim.o   : raw value (like :set), reads return the value
-- vim.opt : option object, accepts tables and :append(), reads need :get()

-- Preserve eol setting for each file.
--
-- Editors have different setting for eol character ('\n')
-- By defaults Nvim adds eol but VS Code does not.
-- Do not check this annoying POSIX conformance.
--
-- See also: https://thoughtbot.com/blog/no-newline-at-end-of-file
vim.o.fixendofline = false

-- Enable undo history.
vim.o.undofile = true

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
vim.o.clipboard = "unnamed"

-- Do not influence to words typed before entering insert mode.
vim.o.backspace = ""

-- Set indentation style.
vim.o.shiftwidth = 0 -- same value as &tabstop
vim.o.tabstop = 4
vim.o.expandtab = true -- toggle with :set et!

-- Automatically change the current working directory to the directory of the current file.
-- Note: When this option is on, some plugins may not work.
--vim.o.autochdir = true

-- Load high contrast color scheme.
--   Screenshots: https://github.com/vim/colorschemes/wiki/Remake-sampler-%E2%80%94-256-colors
--vim.cmd.colorscheme('sorbet')
vim.cmd.colorscheme('murphy')

-- Set line numbers.
vim.o.number = true
vim.o.relativenumber = true
vim.o.numberwidth = 6

-- Set the sign column to automatically adjust its width based on the number of signs.
vim.o.signcolumn = "auto:2-9"

-- Draw the fold column.
vim.o.foldcolumn = "auto"

-- Enable updating the terminal title with the current file name.
vim.o.title = true

-- Always show tab.
--   <n>gt: go to <n>-th tab.
--   g<Tab>: go to last accessed tab.
--   :tabs: List the tab pages and the windows they contain.
vim.o.showtabline = 2

-- Enable highlighting cursor line and screen column.
vim.o.cursorline = true
vim.o.cursorcolumn = true

-- The cursor line will always be in the middle of the window.
vim.o.scrolloff = 999

-- Enable List mode to show whitespaces.
vim.o.list = true

-- Set threshold for reporting number of lines changed.
vim.o.report = 0

-- Set the time of inactivity before triggering the CursorHold event.
vim.o.updatetime = 300

vim.api.nvim_create_autocmd('BufEnter', {
  callback = function(ev)
    local root = vim.fs.root(ev.buf, '.git')
    local ok, lines = pcall(vim.fn.readfile, root and root .. '/.git/HEAD' or '', '', 1)
    vim.b[ev.buf].git_head = ok and lines[1]:gsub('^ref: ', '') or 'N/A'
  end,
})

-- Status line example:
--   (refs/heads/main) .config/nvim/init.lua [+]        12,5           Top/310 SPC-2 [lua] [utf-8,unix,eol]
vim.o.statusline = '(%{exists("b:git_head")?b:git_head:""}) '
  .. vim.o.statusline
  .. "/%L"
  .. " %{&expandtab?'SPC':'TAB'}"
  .. "-%{&tabstop}"
  .. " %y"
  .. " [%{&fileencoding},%{&fileformat},%{&eol?'eol':'noeol'}]"

-- Show diagnostics (LSP/linter messages) as virtual lines below the code,
-- but only for the line under the cursor to keep the buffer uncluttered.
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

  -- AI coding agent
  'https://github.com/coder/claudecode.nvim',
})

--
-- --- AI coding agent ---------------------------------------------------------
--
-- Switching window focus:
--   nvim <-> claude: <C-w> <C-w>
--   claude -> claude (terminal mode): any key that enters insert mode, such as a or i
--   claude (terminal mode) -> claude: <C-\> <C-n>

require("claudecode").setup({
  -- Top-level aliases are supported and forwarded to terminal config
  git_repo_cwd = true,
})

vim.keymap.set("n", "<leader>ac", "<cmd>ClaudeCode --continue<cr>", { desc = "Continue Claude" })
vim.keymap.set("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Resume Claude" })
vim.keymap.set("x", "<leader>ak", function()
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then s, e = e, s end
  local path = vim.fn.expand("%:.")

  vim.cmd("normal! \27") -- Leave visual mode synchronously
  vim.cmd("silent update") -- Save first so line numbers match what Claude reads from disk

  require("claudecode.terminal").send_to_terminal(
    ("Comment %s:%d-%d. Do not change code."):format(path, s, e)
  )
  vim.cmd("ClaudeCodeFocus") -- Focus claude to interrupt the job at any time
end, { desc = "Claude: add comments to selection" })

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
