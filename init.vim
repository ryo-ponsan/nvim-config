"==============================
" 📁 基本設定
"==============================

set number
set relativenumber

set tabstop=4
set shiftwidth=4
set expandtab
set autoindent
set smartindent

set ignorecase
set smartcase
set incsearch
set hlsearch

syntax on
set cursorline
set showmatch
set laststatus=2
set showcmd

set clipboard=unnamedplus
set nobackup
set noswapfile
set nowritebackup

colorscheme desert

"==============================
" ⌨️ キーマップ
"==============================

let mapleader = ","

inoremap jj <Esc>

nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>x :wq<CR>
nnoremap <leader>Q :q!<CR>
nnoremap <leader>n :NERDTreeToggle<CR>

"==============================
" 🔌 プラグイン（vim-plug）
"==============================

if has('nvim')
  let s:plugdir = stdpath('data') . '/plugged'
else
  let s:plugdir = '~/.vim/plugged'
endif
call plug#begin(s:plugdir)

Plug 'preservim/nerdtree'
Plug 'vim-airline/vim-airline'
Plug 'tpope/vim-commentary'
Plug 'morhetz/gruvbox'
Plug 'vim-python/python-syntax'
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope.nvim'
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

" LSP インストーラー
Plug 'williamboman/mason.nvim'
Plug 'williamboman/mason-lspconfig.nvim'

" LSP クライアント
Plug 'neovim/nvim-lspconfig'

" 補完エンジン
Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'

" スニペット
Plug 'L3MON4D3/LuaSnip'
Plug 'saadparwaiz1/cmp_luasnip'

call plug#end()

set background=dark
try
  colorscheme gruvbox
catch /^Vim\%((\a\+)\)\=:E185/
  colorscheme desert
endtry

"==============================
" 🎛 プラグイン補助設定
"==============================

let g:airline_theme='gruvbox'

nnoremap <leader>ff <cmd>Telescope find_files<CR>
nnoremap <leader>fg <cmd>Telescope live_grep<CR>
nnoremap <leader>fb <cmd>Telescope buffers<CR>

"==============================
" 🔧 LSP + 補完設定（Lua）
"==============================

lua << EOF

-- プラグイン未インストール時はスキップ
local ok_mason, mason = pcall(require, "mason")
if not ok_mason then return end

-- Mason: LSP サーバーのインストール管理
mason.setup()
local ok_mlsp, mason_lspconfig = pcall(require, "mason-lspconfig")
if not ok_mlsp then return end
mason_lspconfig.setup({
  ensure_installed = {
    "intelephense",  -- PHP
    "pyright",       -- Python
  },
  automatic_installation = true,
})

-- LSP 共通のキーマップ
local on_attach = function(_, bufnr)
  local opts = { noremap = true, silent = true, buffer = bufnr }
  vim.keymap.set("n", "gd",         vim.lsp.buf.definition,    opts)  -- 定義ジャンプ
  vim.keymap.set("n", "K",          vim.lsp.buf.hover,         opts)  -- 型情報ホバー
  vim.keymap.set("n", "gr",         vim.lsp.buf.references,    opts)  -- 参照一覧
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename,        opts)  -- リネーム
  vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action,   opts)  -- コードアクション
  vim.keymap.set("n", "[d",         vim.diagnostic.goto_prev,  opts)  -- 前のエラー
  vim.keymap.set("n", "]d",         vim.diagnostic.goto_next,  opts)  -- 次のエラー
end

local ok_cmp_lsp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not ok_cmp_lsp then return end
local capabilities = cmp_nvim_lsp.default_capabilities()

local ok_lspconfig, lspconfig = pcall(require, "lspconfig")
if not ok_lspconfig then return end

lspconfig.intelephense.setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

lspconfig.pyright.setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

-- nvim-cmp: 補完エンジン
local ok_cmp, cmp = pcall(require, "cmp")
if not ok_cmp then return end
local ok_snip, luasnip = pcall(require, "luasnip")
if not ok_snip then return end

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"]      = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  }),
})

EOF
