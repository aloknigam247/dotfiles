# dotfiles/neovim

<a href="https://dotfyle.com/aloknigam247/dotfiles-neovim"><img src="https://dotfyle.com/aloknigam247/dotfiles-neovim/badges/plugins?style=flat" /></a>
<a href="https://dotfyle.com/aloknigam247/dotfiles-neovim"><img src="https://dotfyle.com/aloknigam247/dotfiles-neovim/badges/leaderkey?style=flat" /></a>
<a href="https://dotfyle.com/aloknigam247/dotfiles-neovim"><img src="https://dotfyle.com/aloknigam247/dotfiles-neovim/badges/plugin-manager?style=flat" /></a>


## Install Instructions

 > Install requires Neovim 0.9+. Always review the code before installing a configuration.

Clone the repository and install the plugins:

```sh
git clone git@github.com:aloknigam247/dotfiles ~/.config/aloknigam247/dotfiles
NVIM_APPNAME=aloknigam247/dotfiles/neovim nvim --headless +"Lazy! sync" +qa
```

Open Neovim with this config:

```sh
NVIM_APPNAME=aloknigam247/dotfiles/neovim nvim
```

### Neovim on Windows

For Windows, [select `neovim` in the installer](../README.md#install-with-the-menu) instead.
Without this repository's PowerShell profile, set these paths in each new PowerShell session before starting `nvim`
so Neovim can find its settings and installed tools:

```ps1
$env:XDG_CONFIG_HOME = "D:\apps"
$env:XDG_DATA_HOME = "D:\apps"
```

## GUI settings

See the GUI section in [init.vim](init.vim) for Dot cursor settings and Ctrl+mouse-wheel font-size mappings.

## Markdown preview

Requires the local mdview release configured in [init.lua](init.lua). Save the current file, then run `:Mdview`.
Unnamed, modified, unreadable, or non-file buffers are rejected.

## Plugins

### bars-and-lines

+ [Bekaboo/dropbar.nvim](https://dotfyle.com/plugins/Bekaboo/dropbar.nvim)
+ [luukvbaal/statuscol.nvim](https://dotfyle.com/plugins/luukvbaal/statuscol.nvim)
### color

+ [echasnovski/mini.hipatterns](https://dotfyle.com/plugins/echasnovski/mini.hipatterns)
+ [uga-rosa/ccc.nvim](https://dotfyle.com/plugins/uga-rosa/ccc.nvim)
+ [xzbdmw/colorful-menu.nvim](https://dotfyle.com/plugins/xzbdmw/colorful-menu.nvim)
+ [brenoprata10/nvim-highlight-colors](https://dotfyle.com/plugins/brenoprata10/nvim-highlight-colors)
### colorscheme

+ [dgox16/oldworld.nvim](https://dotfyle.com/plugins/dgox16/oldworld.nvim)
+ [projekt0n/github-nvim-theme](https://dotfyle.com/plugins/projekt0n/github-nvim-theme)
+ [uloco/bluloco.nvim](https://dotfyle.com/plugins/uloco/bluloco.nvim)
+ [scottmckendry/cyberdream.nvim](https://dotfyle.com/plugins/scottmckendry/cyberdream.nvim)
+ [sho-87/kanagawa-paper.nvim](https://dotfyle.com/plugins/sho-87/kanagawa-paper.nvim)
+ [folke/tokyonight.nvim](https://dotfyle.com/plugins/folke/tokyonight.nvim)
+ [nxvu699134/vn-night.nvim](https://dotfyle.com/plugins/nxvu699134/vn-night.nvim)
+ [HoNamDuong/hybrid.nvim](https://dotfyle.com/plugins/HoNamDuong/hybrid.nvim)
+ [catppuccin/nvim](https://dotfyle.com/plugins/catppuccin/nvim)
+ [titanzero/zephyrium](https://dotfyle.com/plugins/titanzero/zephyrium)
+ [xero/miasma.nvim](https://dotfyle.com/plugins/xero/miasma.nvim)
+ [nickkadutskyi/jb.nvim](https://dotfyle.com/plugins/nickkadutskyi/jb.nvim)
+ [rebelot/kanagawa.nvim](https://dotfyle.com/plugins/rebelot/kanagawa.nvim)
+ [sainnhe/sonokai](https://dotfyle.com/plugins/sainnhe/sonokai)
+ [EdenEast/nightfox.nvim](https://dotfyle.com/plugins/EdenEast/nightfox.nvim)
### colorscheme-creation

+ [rktjmp/lush.nvim](https://dotfyle.com/plugins/rktjmp/lush.nvim)
### comment

+ [numToStr/Comment.nvim](https://dotfyle.com/plugins/numToStr/Comment.nvim)
+ [folke/todo-comments.nvim](https://dotfyle.com/plugins/folke/todo-comments.nvim)
+ [echasnovski/mini.comment](https://dotfyle.com/plugins/echasnovski/mini.comment)
+ [LudoPinelli/comment-box.nvim](https://dotfyle.com/plugins/LudoPinelli/comment-box.nvim)
+ [danymat/neogen](https://dotfyle.com/plugins/danymat/neogen)
### completion

+ [iguanacucumber/magazine.nvim](https://dotfyle.com/plugins/iguanacucumber/magazine.nvim)
+ [mikavilpas/blink-ripgrep.nvim](https://dotfyle.com/plugins/mikavilpas/blink-ripgrep.nvim)
+ [hrsh7th/nvim-cmp](https://dotfyle.com/plugins/hrsh7th/nvim-cmp)
+ [Saghen/blink.cmp](https://dotfyle.com/plugins/Saghen/blink.cmp)
### csv-files

+ [emmanueltouzery/decisive.nvim](https://dotfyle.com/plugins/emmanueltouzery/decisive.nvim)
### cursorline

+ [RRethy/vim-illuminate](https://dotfyle.com/plugins/RRethy/vim-illuminate)
### debugging

+ [sakhnik/nvim-gdb](https://dotfyle.com/plugins/sakhnik/nvim-gdb)
+ [Willem-J-an/visidata.nvim](https://dotfyle.com/plugins/Willem-J-an/visidata.nvim)
+ [ofirgall/goto-breakpoints.nvim](https://dotfyle.com/plugins/ofirgall/goto-breakpoints.nvim)
+ [lucaSartore/nvim-dap-exception-breakpoints](https://dotfyle.com/plugins/lucaSartore/nvim-dap-exception-breakpoints)
+ [Weissle/persistent-breakpoints.nvim](https://dotfyle.com/plugins/Weissle/persistent-breakpoints.nvim)
+ [igorlfs/nvim-dap-view](https://dotfyle.com/plugins/igorlfs/nvim-dap-view)
+ [theHamsta/nvim-dap-virtual-text](https://dotfyle.com/plugins/theHamsta/nvim-dap-virtual-text)
+ [jonboh/nvim-dap-rr](https://dotfyle.com/plugins/jonboh/nvim-dap-rr)
+ [andrewferrier/debugprint.nvim](https://dotfyle.com/plugins/andrewferrier/debugprint.nvim)
+ [rcarriga/nvim-dap-ui](https://dotfyle.com/plugins/rcarriga/nvim-dap-ui)
+ [mfussenegger/nvim-dap](https://dotfyle.com/plugins/mfussenegger/nvim-dap)
### dependency-management

+ [Zeioth/none-ls-external-sources.nvim](https://dotfyle.com/plugins/Zeioth/none-ls-external-sources.nvim)
+ [Zeioth/none-ls-autoload.nvim](https://dotfyle.com/plugins/Zeioth/none-ls-autoload.nvim)
### diagnostics

+ [folke/trouble.nvim](https://dotfyle.com/plugins/folke/trouble.nvim)
+ [sontungexpt/better-diagnostic-virtual-text](https://dotfyle.com/plugins/sontungexpt/better-diagnostic-virtual-text)
### editing-support

+ [altermo/ultimate-autopair.nvim](https://dotfyle.com/plugins/altermo/ultimate-autopair.nvim)
+ [m4xshen/autoclose.nvim](https://dotfyle.com/plugins/m4xshen/autoclose.nvim)
+ [tzachar/highlight-undo.nvim](https://dotfyle.com/plugins/tzachar/highlight-undo.nvim)
+ [shortcuts/no-neck-pain.nvim](https://dotfyle.com/plugins/shortcuts/no-neck-pain.nvim)
+ [cshuaimin/ssr.nvim](https://dotfyle.com/plugins/cshuaimin/ssr.nvim)
+ [nat-418/boole.nvim](https://dotfyle.com/plugins/nat-418/boole.nvim)
+ [utilyre/sentiment.nvim](https://dotfyle.com/plugins/utilyre/sentiment.nvim)
+ [folke/snacks.nvim](https://dotfyle.com/plugins/folke/snacks.nvim)
+ [echasnovski/mini.splitjoin](https://dotfyle.com/plugins/echasnovski/mini.splitjoin)
+ [gbprod/yanky.nvim](https://dotfyle.com/plugins/gbprod/yanky.nvim)
+ [HiPhish/rainbow-delimiters.nvim](https://dotfyle.com/plugins/HiPhish/rainbow-delimiters.nvim)
+ [gregorias/coerce.nvim](https://dotfyle.com/plugins/gregorias/coerce.nvim)
+ [Wansmer/treesj](https://dotfyle.com/plugins/Wansmer/treesj)
+ [windwp/nvim-autopairs](https://dotfyle.com/plugins/windwp/nvim-autopairs)
+ [echasnovski/mini.move](https://dotfyle.com/plugins/echasnovski/mini.move)
+ [debugloop/telescope-undo.nvim](https://dotfyle.com/plugins/debugloop/telescope-undo.nvim)
+ [johmsalas/text-case.nvim](https://dotfyle.com/plugins/johmsalas/text-case.nvim)
### file-explorer

+ [nvim-tree/nvim-tree.lua](https://dotfyle.com/plugins/nvim-tree/nvim-tree.lua)
+ [b0o/nvim-tree-preview.lua](https://dotfyle.com/plugins/b0o/nvim-tree-preview.lua)
### formatting

+ [echasnovski/mini.align](https://dotfyle.com/plugins/echasnovski/mini.align)
+ [stevearc/conform.nvim](https://dotfyle.com/plugins/stevearc/conform.nvim)
### fuzzy-finder

+ [nvim-telescope/telescope.nvim](https://dotfyle.com/plugins/nvim-telescope/telescope.nvim)
+ [Marskey/telescope-sg](https://dotfyle.com/plugins/Marskey/telescope-sg)
### git

+ [sindrets/diffview.nvim](https://dotfyle.com/plugins/sindrets/diffview.nvim)
+ [FabijanZulj/blame.nvim](https://dotfyle.com/plugins/FabijanZulj/blame.nvim)
+ [9seconds/repolink.nvim](https://dotfyle.com/plugins/9seconds/repolink.nvim)
+ [aaronhallaert/advanced-git-search.nvim](https://dotfyle.com/plugins/aaronhallaert/advanced-git-search.nvim)
+ [echasnovski/mini.diff](https://dotfyle.com/plugins/echasnovski/mini.diff)
+ [lewis6991/gitsigns.nvim](https://dotfyle.com/plugins/lewis6991/gitsigns.nvim)
### icon

+ [kyazdani42/nvim-web-devicons](https://dotfyle.com/plugins/kyazdani42/nvim-web-devicons)
### indent

+ [lukas-reineke/indent-blankline.nvim](https://dotfyle.com/plugins/lukas-reineke/indent-blankline.nvim)
### keybinding

+ [folke/which-key.nvim](https://dotfyle.com/plugins/folke/which-key.nvim)
### lsp

+ [j-hui/fidget.nvim](https://dotfyle.com/plugins/j-hui/fidget.nvim)
+ [kosayoda/nvim-lightbulb](https://dotfyle.com/plugins/kosayoda/nvim-lightbulb)
+ [glepnir/lspsaga.nvim](https://dotfyle.com/plugins/glepnir/lspsaga.nvim)
+ [lewis6991/hover.nvim](https://dotfyle.com/plugins/lewis6991/hover.nvim)
+ [mfussenegger/nvim-lint](https://dotfyle.com/plugins/mfussenegger/nvim-lint)
+ [VidocqH/lsp-lens.nvim](https://dotfyle.com/plugins/VidocqH/lsp-lens.nvim)
+ [neovim/nvim-lspconfig](https://dotfyle.com/plugins/neovim/nvim-lspconfig)
+ [nvimtools/none-ls.nvim](https://dotfyle.com/plugins/nvimtools/none-ls.nvim)
+ [aznhe21/actions-preview.nvim](https://dotfyle.com/plugins/aznhe21/actions-preview.nvim)
+ [Wansmer/symbol-usage.nvim](https://dotfyle.com/plugins/Wansmer/symbol-usage.nvim)
+ [stevearc/aerial.nvim](https://dotfyle.com/plugins/stevearc/aerial.nvim)
+ [rachartier/tiny-inline-diagnostic.nvim](https://dotfyle.com/plugins/rachartier/tiny-inline-diagnostic.nvim)
### lsp-installer

+ [williamboman/mason.nvim](https://dotfyle.com/plugins/williamboman/mason.nvim)
### markdown-and-latex

+ [iamcco/markdown-preview.nvim](https://dotfyle.com/plugins/iamcco/markdown-preview.nvim)
+ [MeanderingProgrammer/render-markdown.nvim](https://dotfyle.com/plugins/MeanderingProgrammer/render-markdown.nvim)
+ [OXY2DEV/markview.nvim](https://dotfyle.com/plugins/OXY2DEV/markview.nvim)
### marks

+ [cbochs/grapple.nvim](https://dotfyle.com/plugins/cbochs/grapple.nvim)
+ [LintaoAmons/bookmarks.nvim](https://dotfyle.com/plugins/LintaoAmons/bookmarks.nvim)
+ [chentoast/marks.nvim](https://dotfyle.com/plugins/chentoast/marks.nvim)
+ [ThePrimeagen/harpoon](https://dotfyle.com/plugins/ThePrimeagen/harpoon)
### motion

+ [folke/flash.nvim](https://dotfyle.com/plugins/folke/flash.nvim)
+ [cbochs/portal.nvim](https://dotfyle.com/plugins/cbochs/portal.nvim)
+ [backdround/neowords.nvim](https://dotfyle.com/plugins/backdround/neowords.nvim)
+ [chrisgrieser/nvim-spider](https://dotfyle.com/plugins/chrisgrieser/nvim-spider)
### nvim-dev

+ [folke/lazydev.nvim](https://dotfyle.com/plugins/folke/lazydev.nvim)
+ [nvim-lua/plenary.nvim](https://dotfyle.com/plugins/nvim-lua/plenary.nvim)
+ [jbyuki/one-small-step-for-vimkind](https://dotfyle.com/plugins/jbyuki/one-small-step-for-vimkind)
+ [MunifTanjim/nui.nvim](https://dotfyle.com/plugins/MunifTanjim/nui.nvim)
+ [OXY2DEV/helpview.nvim](https://dotfyle.com/plugins/OXY2DEV/helpview.nvim)
### plugin-manager

+ [folke/lazy.nvim](https://dotfyle.com/plugins/folke/lazy.nvim)
### quickfix

+ [kevinhwang91/nvim-bqf](https://dotfyle.com/plugins/kevinhwang91/nvim-bqf)
### remote-development

+ [nosduco/remote-sshfs.nvim](https://dotfyle.com/plugins/nosduco/remote-sshfs.nvim)
### scrollbar

+ [dstein64/nvim-scrollview](https://dotfyle.com/plugins/dstein64/nvim-scrollview)
### search

+ [nvim-telescope/telescope-frecency.nvim](https://dotfyle.com/plugins/nvim-telescope/telescope-frecency.nvim)
+ [MagicDuck/grug-far.nvim](https://dotfyle.com/plugins/MagicDuck/grug-far.nvim)
### session

+ [rmagatti/auto-session](https://dotfyle.com/plugins/rmagatti/auto-session)
### snippet

+ [rafamadriz/friendly-snippets](https://dotfyle.com/plugins/rafamadriz/friendly-snippets)
+ [dcampos/nvim-snippy](https://dotfyle.com/plugins/dcampos/nvim-snippy)
### statusline

+ [nvim-lualine/lualine.nvim](https://dotfyle.com/plugins/nvim-lualine/lualine.nvim)
+ [b0o/incline.nvim](https://dotfyle.com/plugins/b0o/incline.nvim)
### syntax

+ [m-demare/hlargs.nvim](https://dotfyle.com/plugins/m-demare/hlargs.nvim)
+ [echasnovski/mini.surround](https://dotfyle.com/plugins/echasnovski/mini.surround)
+ [nvim-treesitter/nvim-treesitter](https://dotfyle.com/plugins/nvim-treesitter/nvim-treesitter)
+ [nvim-treesitter/nvim-treesitter-textobjects](https://dotfyle.com/plugins/nvim-treesitter/nvim-treesitter-textobjects)
+ [kylechui/nvim-surround](https://dotfyle.com/plugins/kylechui/nvim-surround)
### tabline

+ [akinsho/bufferline.nvim](https://dotfyle.com/plugins/akinsho/bufferline.nvim)
+ [romgrk/barbar.nvim](https://dotfyle.com/plugins/romgrk/barbar.nvim)
### terminal-integration

+ [akinsho/toggleterm.nvim](https://dotfyle.com/plugins/akinsho/toggleterm.nvim)
### test

+ [andythigpen/nvim-coverage](https://dotfyle.com/plugins/andythigpen/nvim-coverage)
+ [nvim-neotest/neotest](https://dotfyle.com/plugins/nvim-neotest/neotest)
### utility

+ [stevearc/dressing.nvim](https://dotfyle.com/plugins/stevearc/dressing.nvim)
+ [kndndrj/nvim-dbee](https://dotfyle.com/plugins/kndndrj/nvim-dbee)
+ [jbyuki/instant.nvim](https://dotfyle.com/plugins/jbyuki/instant.nvim)
+ [folke/noice.nvim](https://dotfyle.com/plugins/folke/noice.nvim)
+ [rcarriga/nvim-notify](https://dotfyle.com/plugins/rcarriga/nvim-notify)
+ [kevinhwang91/nvim-ufo](https://dotfyle.com/plugins/kevinhwang91/nvim-ufo)
+ [echasnovski/mini.nvim](https://dotfyle.com/plugins/echasnovski/mini.nvim)
## Language Servers

+ lua_ls


 This readme was generated by [Dotfyle](https://dotfyle.com)
