-- Neovim config: one file, read it top to bottom.
--
-- Sections: 1. options  2. keymaps  3. plugins (lazy.nvim)
--
-- Needs Neovim >= 0.11. Neovim's defaults are already good (see :h vim_diff),
-- so this file only lists what differs from them. Neovim's own mappings stay
-- as they are: gc to comment, grn/gra/grr/gri/K for LSP, [d ]d for
-- diagnostics, Ctrl-L to clear search highlight, and so on.
-- Helpful commands: :h <topic>, :checkhealth, :Lazy.

-- Leader keys must be set before lazy.nvim loads, so plugin mappings pick
-- them up. Space is easy to reach and does nothing useful in normal mode.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Nothing here uses plugins written in Node, Perl, Python or Ruby. Turning
-- those providers off skips probing for them at startup and keeps their
-- warnings out of :checkhealth.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

--------------------------------------------------------------------------------
-- 1. Options (:h option-list)
--------------------------------------------------------------------------------
local opt = vim.opt

-- Line numbers help with jumps like 12G and when reading errors.
opt.number = true
-- Uncomment for relative numbers, handy for counts like 5j or d3k.
-- opt.relativenumber = true

-- Search ignores case unless the pattern has an uppercase letter.
opt.ignorecase = true
opt.smartcase = true
-- Preview :s substitutions live, with off-screen matches in a split.
opt.inccommand = "split"

-- Share yank/paste with the macOS clipboard. Scheduled because loading the
-- clipboard provider can slow down startup.
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)

-- Keep undo history after a file is closed (stored under stdpath("state")).
opt.undofile = true

-- Always show the sign column, so gitsigns and diagnostics don't make the
-- text jump left and right as signs come and go.
opt.signcolumn = "yes"

-- Open new splits to the right and below, where most people expect them.
opt.splitright = true
opt.splitbelow = true

-- Indent with 2 spaces by default. Filetype plugins override this where a
-- language has its own convention (e.g. Go uses tabs).
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2

-- Keep a few lines of context above and below the cursor when scrolling.
opt.scrolloff = 8

-- Ask to save instead of failing when quitting with unsaved changes.
opt.confirm = true

--------------------------------------------------------------------------------
-- 2. Keymaps
--------------------------------------------------------------------------------
-- Plugin mappings live with their plugin in section 3, so removing a plugin
-- also removes its mappings. Press <Space> and wait: which-key lists them.

--------------------------------------------------------------------------------
-- 3. Plugins (lazy.nvim, :h lazy.nvim)
--------------------------------------------------------------------------------
-- Install lazy.nvim on first start. Clone over SSH, never https.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "git@github.com:folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Cloning lazy.nvim failed (is your GitHub SSH key set up?):\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Fuzzy finder for files, text, buffers and help.
  -- Live grep needs ripgrep (brew install ripgrep).
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Grep in files" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Search help" },
    },
    opts = {},
  },

  -- Edit directories like a normal buffer: rename, move or delete files by
  -- editing lines, then :w. Replaces netrw.
  {
    "stevearc/oil.nvim",
    -- Loaded at startup so `nvim .` opens oil instead of netrw.
    lazy = false,
    keys = {
      -- '-' goes "up" to the parent directory, as in vim-vinegar.
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
    },
    opts = {},
  },

  -- Git changes in the sign column, plus :Gitsigns for blame, hunk preview,
  -- stage/reset. Add mappings here once you use something often.
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },

  -- Shows the possible keys after a prefix (e.g. <Space>) as a popup.
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      -- Name the <leader>f group so the popup reads "find" instead of "+1 keymap".
      spec = { { "<leader>f", group = "find" } },
    },
  },
}, {
  -- Clone every plugin over SSH, never https.
  git = { url_format = "git@github.com:%s.git" },
  -- No plugin here needs luarocks; this avoids its setup and health warnings.
  rocks = { enabled = false },
  -- Use Neovim's default colorscheme while plugins install.
  install = { colorscheme = { "default" } },
})
