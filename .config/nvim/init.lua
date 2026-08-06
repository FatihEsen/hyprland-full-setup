-- ========================================================================== --
-- 1. LAZY.NVIM BOOTSTRAP
-- ========================================================================== --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ========================================================================== --
-- 2. PLUGINLER (EKLENTİLER)
-- ========================================================================== --
require("lazy").setup({
  -- Renk Teması: Catppuccin Mocha
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = false,
        term_colors = true,
        integrations = {
          cmp = true,
          gitsigns = true,
          nvimtree = true,
          treesitter = true,
          notify = false,
          mini = {
            enabled = true,
            indentscope_color = "",
          },
        },
      })
      vim.cmd.colorscheme "catppuccin-mocha"
    end,
  },

  -- Kod Renklendirme
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local configs = require("nvim-treesitter")
      configs.setup({
        ensure_installed = { "lua", "markdown", "markdown_inline", "python", "bash" },
        highlight = { enable = true },
      })
    end,
  },

  -- Gerekli Kütüphane Bağımlılığı
  { "nvim-lua/plenary.nvim" },

  -- Yerel Yapay Zeka (Ollama) Entegrasyonu (GÜNCELLENDİ)
  {
    "olimorris/codecompanion.nvim",
    lazy = false, -- Eklentiyi hemen yükle, geciktirme
    cmd = { "CodeCompanion", "CodeCompanionActions", "CodeCompanionToggle", "CodeCompanionAdd" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("codecompanion").setup({
        strategies = {
          chat = { adapter = "ollama" },
          inline = { adapter = "ollama" },
          agent = { adapter = "ollama" },
        },
        adapters = {
          ollama = function()
            return require("codecompanion.adapters").extend("ollama", {
              env = {
                url = "http://127.0.0.1:11434",
              },
              schema = {
                model = {
                  default = "qwen2.5-coder:7b",
                },
                num_ctx = {
                  default = 8192,
                },
              },
            })
          end,
        },
      })
    end,
  },
})

-- ========================================================================== --
-- 3. TEMEL AYARLAR
-- ========================================================================== --
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 300
vim.opt.wrap = false
vim.opt.swapfile = false
vim.opt.backup = false

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.background = "dark"
vim.opt.showmode = false

vim.opt.laststatus = 2
vim.opt.statusline = [[ %f %m %= %l:%c  %p%% ]]

-- ========================================================================== --
-- 4. KISAYOL TUŞLARI (KEYMAPS)
-- ========================================================================== --
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Mevcut Keymap'leriniz
vim.keymap.set("i", "jj", "<ESC>", { silent = true })
vim.keymap.set("n", "<leader>q", ":q<CR>", { silent = true })
vim.keymap.set("n", "<leader>w", ":w<CR>", { silent = true })
vim.keymap.set("n", "<leader>e", ":Explore<CR>", { silent = true })
vim.keymap.set({"n", "v"}, "H", "^", { silent = true })
vim.keymap.set({"n", "v"}, "L", "$", { silent = true })
vim.keymap.set("n", "<leader>sh", ":split<CR>", { silent = true })
vim.keymap.set("n", "<leader>sv", ":vsplit<CR>", { silent = true })
vim.keymap.set("n", "<leader>t", ":tabnew<CR>", { silent = true })
vim.keymap.set("n", "<leader>x", ":tabclose<CR>", { silent = true })
vim.keymap.set("n", "<leader>l", ":Lazy<CR>", { silent = true })
vim.keymap.set("v", "<C-c>", '"+y', { silent = true })

-- Yapay Zeka (CodeCompanion) Tuş Atamaları (GÜNCEL KOMUTLAR)
local opts = { noremap = true, silent = true }
vim.keymap.set({ "n", "v" }, "<leader>cc", "<cmd>CodeCompanionChat Toggle<cr>", opts) -- Yan sohbet panelini açar/kapatır
vim.keymap.set({ "n", "v" }, "<leader>ci", "<cmd>CodeCompanion<cr>", opts)             -- Satır içi (inline) komut girişi
vim.keymap.set({ "n", "v" }, "<leader>ca", "<cmd>CodeCompanionActions<cr>", opts)      -- Hazır aksiyon menüsü
