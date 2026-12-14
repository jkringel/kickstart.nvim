--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- ============================================================
-- SECTION 1: FOUNDATION
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: You can change these options as you wish!
  --  For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  --  Experiment for yourself to see if you like it!
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true

  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`

  -- Clear highlights on search when pressing <Esc> in normal mode
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- TIP: Disable arrow keys in normal mode
  -- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  -- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  -- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  -- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- Keybinds to make split navigation easier.
  --  Use CTRL+<hjkl> to switch between windows
  --
  --  See `:help wincmd` for a list of all window commands
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Highlight yanked and pasted text
  --  Try it with `yap` then `p` in normal mode
  --  See `:help vim.hl.hl_op()`
  vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
    desc = 'Highlight yanked and pasted text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function() vim.hl.hl_op() end,
  })

  -- Keep synthetic buffers (terminals, jdtls decompiled sources) out of the
  -- buffer list so pickers and :bnext cycling only see real files
  local unlist_group = vim.api.nvim_create_augroup('unlist-synthetic-buffers', { clear = true })
  vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'Unlist terminal buffers',
    group = unlist_group,
    callback = function() vim.bo.buflisted = false end,
  })
  vim.api.nvim_create_autocmd('BufEnter', {
    desc = 'Unlist jdtls decompiled source buffers',
    group = unlist_group,
    pattern = 'jdt://*',
    callback = function() vim.bo.buflisted = false end,
  })
end

-- ============================================================
-- SECTION 2: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
  -- [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  To inspect plugin state and pending updates, run
  --    :lua vim.pack.update(nil, { offline = true })
  --
  --  To update plugins, run
  --    :lua vim.pack.update()
  --
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
        return
      end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

--- Because most plugins are hosted on GitHub, you can use the helper
--- function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

-- ============================================================
-- SECTION 3: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
  -- [[ Installing and Configuring Plugins ]]
  --
  -- To install a plugin simply call `vim.pack.add` with its git url.
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
  -- You can also have more advanced specs, which we will talk about later.
  --
  -- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
  --
  -- For example, lets say we want to install `guess-indent.nvim` - a plugin for
  -- automatically detecting and setting the indentation.
  --
  -- We first install it from https://github.com/NMAC427/guess-indent.nvim
  -- and then call its `setup()` function to start it with default settings.
  vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  -- guess-indent has nothing to detect in new/empty files, which then fall back to 8-wide hard tabs.
  -- Default Java to 4 spaces to match spotless.
  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Default Java indentation to 4 spaces',
    group = vim.api.nvim_create_augroup('java-indent', { clear = true }),
    pattern = 'java',
    callback = function()
      vim.bo.expandtab = true
      vim.bo.shiftwidth = 4
      vim.bo.tabstop = 4
      vim.bo.softtabstop = 4
    end,
  })

  -- Here is a more advanced configuration example that passes options to `gitsigns.nvim`
  --
  -- See `:help gitsigns` to understand what each configuration key does.
  -- Adds git related signs to the gutter, as well as utilities for managing changes
  vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
  require('gitsigns').setup {
    signs = {
      add = { text = '+' }, ---@diagnostic disable-line: missing-fields
      change = { text = '~' }, ---@diagnostic disable-line: missing-fields
      delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
      topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
      changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
    },
  }

  -- Useful plugin to show you pending keybinds.
  vim.pack.add { gh 'folke/which-key.nvim' }
  require('which-key').setup {
    -- Delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },
    -- Document existing key chains
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]est' },
      { '<leader>d', group = '[D]ebug' },
      { '<leader>T', group = '[T]oggle' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
    },
  }

  -- [[ Colorscheme ]]
  -- You can easily change to a different colorscheme.
  -- Change the name of the colorscheme plugin below, and then
  -- change the command under that to load whatever the name of that colorscheme is.
  --
  -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
  vim.pack.add { gh 'folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    styles = {
      comments = { italic = false }, -- Disable italics in comments
    },
  }

  -- Load the colorscheme here.
  -- Like many other themes, this one has different styles, and you could load
  -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  vim.cmd.colorscheme 'tokyonight-night'

  -- Highlight todo, notes, etc in comments
  vim.pack.add { gh 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = false }

  -- [[ mini.nvim ]]
  --  A collection of various small independent plugins/modules
  vim.pack.add { gh 'nvim-mini/mini.nvim' }

  -- If a nerd font is available, load the icons module for pretty icons in various plugins.
  if vim.g.have_nerd_font then
    require('mini.icons').setup()
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim, oil.nvim)
    MiniIcons.mock_nvim_web_devicons()
  end

  -- Better Around/Inside textobjects
  --
  -- Examples:
  --  - va)  - [V]isually select [A]round [)]paren
  --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
  --  - ci'  - [C]hange [I]nside [']quote
  require('mini.ai').setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }

  -- Add/delete/replace surroundings (brackets, quotes, etc.)
  --
  -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
  -- - sd'   - [S]urround [D]elete [']quotes
  -- - sr)'  - [S]urround [R]eplace [)] [']
  require('mini.surround').setup()

  -- Simple and easy statusline.
  --  You could remove this setup call if you don't like it,
  --  and try some other statusline plugin
  local statusline = require 'mini.statusline'
  -- Set `use_icons` to true if you have a Nerd Font
  statusline.setup { use_icons = vim.g.have_nerd_font }

  -- You can configure sections in the statusline by overriding their
  -- default behavior. For example, here we set the section for
  -- cursor location to LINE:COLUMN
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  -- ... and there is more!
  --  Check out: https://github.com/nvim-mini/mini.nvim

  -- [[ oil.nvim ]] - File explorer that lets you edit your filesystem like a buffer
  vim.pack.add { gh 'stevearc/oil.nvim' }
  require('oil').setup {
    -- oil defaults to signcolumn=no and the window-local value can stick to the window
    -- after opening a file, hiding neotest/gitsigns signs; keep it at our global 'yes'
    win_options = { signcolumn = 'yes' },
  }
  vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })
end

-- ============================================================
-- SECTION 4: SEARCH & NAVIGATION
-- Telescope setup, keymaps, LSP picker mappings
-- ============================================================
do
  -- [[ Fuzzy Finder (files, lsp, etc) ]]
  --
  -- Telescope is a fuzzy finder that comes with a lot of different things that
  -- it can fuzzy find! It's more than just a "file finder", it can search
  -- many different aspects of Neovim, your workspace, LSP, and more!
  --
  -- There are lots of other alternative pickers (like snacks.picker, or fzf-lua)
  -- so feel free to experiment and see what you like!
  --
  -- The easiest way to use Telescope, is to start by doing something like:
  --  :Telescope help_tags
  --
  -- After running this command, a window will open up and you're able to
  -- type in the prompt window. You'll see a list of `help_tags` options and
  -- a corresponding preview of the help.
  --
  -- Two important keymaps to use while in Telescope are:
  --  - Insert mode: <c-/>
  --  - Normal mode: ?
  --
  -- This opens a window that shows you all of the keymaps for the current
  -- Telescope picker. This is really useful to discover what Telescope can
  -- do as well as how to actually do it!

  ---@type (string | vim.pack.Spec)[]
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim') end

  -- NOTE: You can install multiple plugins at once
  vim.pack.add(telescope_plugins)

  -- See `:help telescope` and `:help telescope.setup()`
  require('telescope').setup {
    defaults = {
      path_display = { 'filename_first' },
      layout_strategy = 'flex',
      layout_config = {
        flex = { flip_columns = 120 },
        vertical = { preview_cutoff = 20 },
      },
    },
    -- pickers = {}
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }

  -- Enable Telescope extensions if they are installed
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  -- See `:help telescope.builtin`
  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

  -- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
  -- If you later switch picker plugins, this is where to update these mappings.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf

      -- Find references for the word under your cursor.
      vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })

      -- Jump to the implementation of the word under your cursor.
      -- Useful when your language has ways of declaring types without an actual implementation.
      vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })

      -- Jump to the definition of the word under your cursor.
      -- This is where a variable was first declared, or where a function is defined, etc.
      -- To jump back, press <C-t>.
      vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })

      -- Fuzzy find all the symbols in your current document.
      -- Symbols are things like variables, functions, types, etc.
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })

      -- Fuzzy find all the symbols in your current workspace.
      -- Similar to document symbols, except searches over your entire project.
      vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = 'Open Workspace Symbols' })

      -- Jump to the type of the word under your cursor.
      -- Useful when you're not sure what type a variable is and you want to see
      -- the definition of its *type*, not where it was *defined*.
      vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
    end,
  })

  -- Override default behavior and theme when searching
  vim.keymap.set('n', '<leader>/', function()
    -- You can pass additional configuration to Telescope to change the theme, layout, etc.
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })

  -- It's also possible to pass additional configuration options.
  --  See `:help telescope.builtin.live_grep()` for information about particular keys
  vim.keymap.set(
    'n',
    '<leader>s/',
    function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end,
    { desc = '[S]earch [/] in Open Files' }
  )

  -- Shortcut for searching your Neovim configuration files
  vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })
end

-- ============================================================
-- SECTION 5: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
  -- [[ LSP Configuration ]]
  -- Brief aside: **What is LSP?**
  --
  -- LSP is an initialism you've probably heard, but might not understand what it is.
  --
  -- LSP stands for Language Server Protocol. It's a protocol that helps editors
  -- and language tooling communicate in a standardized fashion.
  --
  -- In general, you have a "server" which is some tool built to understand a particular
  -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
  -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
  -- processes that communicate with some "client" - in this case, Neovim!
  --
  -- LSP provides Neovim with features like:
  --  - Go to definition
  --  - Find references
  --  - Autocompletion
  --  - Symbol Search
  --  - and more!
  --
  -- Thus, Language Servers are external tools that must be installed separately from
  -- Neovim. This is where `mason` and related plugins come into play.
  --
  -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
  -- and elegantly composed help section, `:help lsp-vs-treesitter`

  -- Useful status updates for LSP.
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- NOTE: Remember that Lua is a real programming language, and as such it is possible
      -- to define small helper and utility functions so you don't have to repeat yourself.
      --
      -- In this case, we create a function that lets us more easily define mappings specific
      -- for LSP related items. It sets the mode, buffer and description for us each time.
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      -- Rename the variable under your cursor.
      --  Most Language Servers support renaming across files, etc.
      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

      -- Execute a code action, usually your cursor needs to be on top of an error
      -- or a suggestion from your LSP for this to activate.
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

      -- WARN: This is not Goto Definition, this is Goto Declaration.
      --  For example, in C this would take you to the header.
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      -- The following code creates a keymap to toggle inlay hints in your
      -- code, if the language server you are using supports them
      --
      -- This may be unwanted, since they displace some of your code
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>Th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  -- Enable the following language servers
  --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
  --  See `:help lsp-config` for information about keys and how to configure
  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- clangd = {},
    -- gopls = {},
    pyright = {
      -- pyright doesn't detect project virtualenvs on its own; point it at
      -- <root>/.venv (uv/poetry convention) so third-party imports resolve
      before_init = function(_, config)
        local venv_python = config.root_dir and (config.root_dir .. '/.venv/bin/python')
        if venv_python and vim.uv.fs_stat(venv_python) then
          config.settings = config.settings or {}
          config.settings.python = config.settings.python or {}
          config.settings.python.pythonPath = venv_python
        end
      end,
    },

    rust_analyzer = {
      settings = {
        ['rust-analyzer'] = {
          check = { command = 'clippy' }, -- clippy lints in the editor instead of plain `cargo check`
        },
      },
    },
    --
    -- Some languages (like typescript) have entire language plugins that can be useful:
    --    https://github.com/pmizio/typescript-tools.nvim
    --
    -- TypeScript: both servers are installed; which one attaches is decided per project below.
    tsc = {}, -- TypeScript 7's built-in language server (Mason package: tsc)
    ts_ls = {}, -- typescript-language-server, for projects pinned to TypeScript < 7
    eslint = {}, -- only attaches in projects with an ESLint config
    jsonls = {},

    stylua = {}, -- Used to format Lua code

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
        end

        local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
    gh 'mason-org/mason-lspconfig.nvim',
    gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  }

  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup {}

  -- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
  require('mason-lspconfig').setup {
    automatic_enable = false, -- servers are enabled explicitly below via vim.lsp.enable
  }

  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools, you can run
  --    :Mason
  --
  -- You can press `g?` for help in this menu.
  local ensure_installed = vim.tbl_keys(servers or {})
  -- rust-analyzer comes from rustup, not Mason, so it always matches the active toolchain
  ensure_installed = vim.tbl_filter(function(name) return name ~= 'rust_analyzer' end, ensure_installed)
  -- jdtls comes from Homebrew, not Mason, so it stays updated with brew and matches the Claude Code jdtls-lsp plugin
  vim.list_extend(ensure_installed, {
    'java-debug-adapter', -- jdtls plugin that adds the DAP server; handed to jdtls as a bundle below
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  -- [[ TypeScript server selection ]]
  -- `tsc` (TypeScript 7's built-in server) rejects projects on older TypeScript, e.g. any tsconfig
  -- that still sets `baseUrl`. Pick per project from the nearest node_modules/typescript:
  --   TypeScript >= 7, or no local TypeScript at all  -> tsc
  --   TypeScript  < 7                                 -> ts_ls
  -- Each server keeps its stock root detection from nvim-lspconfig; it is only gated.
  local function project_typescript_major(bufnr)
    local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
    local candidates = { dir }
    for parent in vim.fs.parents(dir) do
      table.insert(candidates, parent)
    end
    for _, p in ipairs(candidates) do
      local pkg = p .. '/node_modules/typescript/package.json'
      if vim.uv.fs_stat(pkg) then
        local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), '\n'))
        return ok and tonumber((json.version or ''):match '^(%d+)') or nil
      end
    end
    return nil
  end
  local ts_server_wanted = {
    tsc = function(major) return major == nil or major >= 7 end,
    ts_ls = function(major) return major ~= nil and major < 7 end,
  }
  for name, wanted in pairs(ts_server_wanted) do
    local default_root_dir = vim.lsp.config[name].root_dir
    servers[name].root_dir = function(bufnr, on_dir)
      if not wanted(project_typescript_major(bufnr)) then return end
      if type(default_root_dir) == 'function' then return default_root_dir(bufnr, on_dir) end
      local root = vim.fs.root(bufnr, { 'package.json', '.git' })
      if root then on_dir(root) end
    end
  end

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end

  -- [[ Java (nvim-jdtls) ]]
  -- jdtls is started per-buffer by nvim-jdtls (not via vim.lsp.enable), so it needs its own attach
  vim.pack.add { gh 'mfussenegger/nvim-jdtls' }
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'java',
    group = vim.api.nvim_create_augroup('jdtls-start', { clear = true }),
    callback = function()
      local jdtls = require 'jdtls'
      -- Root at the repo, not the nearest module pom: in multi-module Maven projects one
      -- jdtls instance must own every module, or cross-module requests (e.g. neotest-java
      -- test runs) fail with "Given URI does not belong to any Java project".
      local root_dir = vim.fs.root(0, { '.git', 'mvnw', 'gradlew' }) or vim.fn.getcwd()
      local workspace_dir = vim.fn.stdpath 'cache' .. '/jdtls-workspace/' .. vim.fn.fnamemodify(root_dir, ':p:gs?/?-?')

      -- java-debug is a jdtls plugin, not a standalone adapter: jdtls loads this jar as a bundle and serves
      -- DAP through it. `setup_dap` in on_attach registers the resulting `java` adapter with nvim-dap.
      local bundles =
        vim.fn.glob(vim.fn.stdpath 'data' .. '/mason/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar', true, true)

      jdtls.start_or_attach {
        cmd = {
          '/opt/homebrew/bin/jdtls', -- absolute path: Mason's bin is prepended to PATH and would otherwise win
          '--java-executable',
          -- brew's openjdk is jdtls's declared dependency, so it tracks whatever Java the bottle needs
          -- (1.63.0 requires 25+; pinning temurin-21 here made it exit at startup)
          '/opt/homebrew/opt/openjdk/bin/java',
          '-data',
          workspace_dir,
        },
        root_dir = root_dir,
        capabilities = require('blink.cmp').get_lsp_capabilities(),
        init_options = { bundles = bundles },
        settings = {
          java = {
            configuration = {
              -- The services target Java 11 (the IntelliJ run configs pin JRE 11) but jdtls runs on brew's openjdk (cmd above).
              -- Without this mapping the JavaSE-11 execution environment falls back to that JDK and debug
              -- launches would start the app on the wrong JDK.
              runtimes = {
                { name = 'JavaSE-11', path = '/Library/Java/JavaVirtualMachines/temurin-11.jdk/Contents/Home', default = true },
                { name = 'JavaSE-21', path = '/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home' },
              },
            },
          },
        },
        on_attach = function()
          require('jdtls').setup_dap { hotcodereplace = 'auto' }
          -- setup_dap also registers a provider that scans the workspace for main classes on every
          -- dap.continue(). On our multi-module repos it blows its 2s budget ("Discovering main classes
          -- took too long") and would only duplicate the IntelliJ configs, so drop it.
          require('dap').providers.configs['jdtls'] = nil
        end,
      }
    end,
  })

  -- [[ Rust (crates.nvim) ]]
  -- Version hints, update/upgrade code actions, and completion for dependencies in Cargo.toml.
  -- Runs as an in-process LSP, so it works through the standard LSP keymaps and blink.cmp.
  vim.pack.add { gh 'saecki/crates.nvim' }
  require('crates').setup {
    lsp = { enabled = true, actions = true, completion = true, hover = true },
  }
end

-- ============================================================
-- SECTION 6: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]
  vim.pack.add { gh 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- Format on save everywhere except these languages
      local disable_filetypes = { java = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
      return { timeout_ms = 500 }
    end,
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = {
      java = { 'spotless' },
      -- rust = { 'rustfmt' },
      -- Conform can also run multiple formatters sequentially
      -- python = { "isort", "black" },
      --
      -- You can use 'stop_after_first' to run the first available formatter from the list
      -- javascript = { "prettierd", "prettier", stop_after_first = true },

      -- Prettier only in repos that use it (see require_cwd below). No LSP fallback, so repos without
      -- Prettier aren't reformatted by the TypeScript server's own style.
      javascript = { 'prettierd', lsp_format = 'never' },
      javascriptreact = { 'prettierd', lsp_format = 'never' },
      typescript = { 'prettierd', lsp_format = 'never' },
      typescriptreact = { 'prettierd', lsp_format = 'never' },
    },
    formatters = {
      -- Skip projects with no Prettier config file or "prettier" key in package.json
      prettierd = { require_cwd = true },
      spotless = {
        command = 'mvnd',
        -- `spotlessFiles` takes Java regexes matched against absolute paths, so quote the
        -- filename with \Q...\E rather than escaping it (vim.pesc would emit Lua escapes).
        args = function(_, ctx) return { 'spotless:apply', '-DspotlessFiles=\\Q' .. ctx.filename .. '\\E', '-q' } end,
        stdin = false,
        cwd = require('conform.util').root_file { 'pom.xml' },
      },
    },
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })
end

-- ============================================================
-- SECTION 7: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================
do
  -- [[ Snippet Engine ]]

  -- NOTE: You can also specify plugin using a version range for its git tag.
  --  See `:help vim.version.range()` for more info
  vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
  require('luasnip').setup {}

  -- `friendly-snippets` contains a variety of premade snippets.
  --    See the README about individual language/framework/plugin snippets:
  --    https://github.com/rafamadriz/friendly-snippets
  --
  -- vim.pack.add { gh 'rafamadriz/friendly-snippets' }
  -- require('luasnip.loaders.from_vscode').lazy_load()

  -- [[ Autocomplete Engine ]]
  vim.pack.add {
    { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' },
    gh 'mayromr/blink-cmp-dap', -- debug REPL completions from the debug adapter (java-debug)
  }
  require('blink.cmp').setup {
    keymap = {
      -- 'default' (recommended) for mappings similar to built-in completions
      --   <c-y> to accept ([y]es) the completion.
      --    This will auto-import if your LSP supports it.
      --    This will expand snippets if the LSP sent a snippet.
      -- 'super-tab' for tab to accept
      -- 'enter' for enter to accept
      -- 'none' for no mappings
      --
      -- For an understanding of why the 'default' preset is recommended,
      -- you will need to read `:help ins-completion`
      --
      -- No, but seriously. Please read `:help ins-completion`, it is really good!
      --
      -- All presets have the following mappings:
      -- <tab>/<s-tab>: move to right/left of your snippet expansion
      -- <c-space>: Open menu or open docs if already open
      -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
      -- <c-e>: Hide menu
      -- <c-k>: Toggle signature help
      --
      -- See `:help blink-cmp-config-keymap` for defining your own keymap
      preset = 'default',

      -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
      --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
    },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    completion = {
      -- By default, you may press `<c-space>` to show the documentation.
      -- Optionally, set `auto_show = true` to show the documentation after a delay.
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets' },
      per_filetype = { ['dap-repl'] = { 'dap' } },
      providers = {
        dap = { name = 'dap', module = 'blink-cmp-dap' },
      },
    },

    snippets = { preset = 'luasnip' },

    -- The rust fuzzy matcher (prebuilt binary, downloaded on first use) is what
    -- enables typo tolerance, proximity boosting, and frecency ranking - all of
    -- which are inert under the Lua implementation. Falls back to Lua with a
    -- warning if the binary is unavailable.
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'prefer_rust_with_warning' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },

    cmdline = {
      completion = {
        -- Menu as you type in `:` commands and input() prompts (e.g. dap-view's watch expressions), not `/` search
        menu = { auto_show = function() return vim.fn.getcmdtype() == ':' or vim.fn.getcmdtype() == '@' end },
        -- Nothing selected until <Tab>/<C-n>, so <CR> runs what you typed
        list = { selection = { preselect = false } },
      },
    },
  }
end

-- ============================================================
-- SECTION 8: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  -- NOTE: You can also specify a branch or a specific commit
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  -- Ensure basic parsers are installed
  local parsers = {
    'bash',
    'c',
    'diff',
    'html',
    'lua',
    'luadoc',
    'markdown',
    'markdown_inline',
    'query',
    'vim',
    'vimdoc',
    'java',
    'python',
    'typescript',
    'tsx',
    'javascript',
    'json',
    'rust',
    'toml',
  }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if the buffer is valid (might not be after install completes)
    if not vim.api.nvim_buf_is_valid(buf) then return end

    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then return end

    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Enable treesitter based folds
    -- For more info on folds see `:help folds`
    -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    -- vim.wo.foldmethod = 'expr'

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 8B: TREESITTER TEXTOBJECTS
-- AST-aware text objects (vaf/vif/vac/vic), motions (]m/[m, ]]/[[), and arg swap
-- ============================================================
do
  vim.pack.add { gh 'nvim-treesitter/nvim-treesitter-textobjects' }

  require('nvim-treesitter-textobjects').setup {
    select = { lookahead = true },
    move = { set_jumps = true },
  }

  -- Select around/inside function or class.
  -- Overrides mini.ai's `f` (function call); use `ab`/`ib` or `a(`/`i(` for the argument list of a call.
  local select = require('nvim-treesitter-textobjects.select').select_textobject
  vim.keymap.set({ 'x', 'o' }, 'af', function() select('@function.outer', 'textobjects') end, { desc = 'Around function' })
  vim.keymap.set({ 'x', 'o' }, 'if', function() select('@function.inner', 'textobjects') end, { desc = 'Inside function' })
  vim.keymap.set({ 'x', 'o' }, 'ac', function() select('@class.outer', 'textobjects') end, { desc = 'Around class' })
  vim.keymap.set({ 'x', 'o' }, 'ic', function() select('@class.inner', 'textobjects') end, { desc = 'Inside class' })

  -- Motions: jump between functions / classes (composes with operators, e.g. d]m to delete to next method).
  local move = require 'nvim-treesitter-textobjects.move'
  vim.keymap.set({ 'n', 'x', 'o' }, ']m', function() move.goto_next_start('@function.outer', 'textobjects') end, { desc = 'Next method start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[m', function() move.goto_previous_start('@function.outer', 'textobjects') end, { desc = 'Previous method start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']M', function() move.goto_next_end('@function.outer', 'textobjects') end, { desc = 'Next method end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[M', function() move.goto_previous_end('@function.outer', 'textobjects') end, { desc = 'Previous method end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']]', function() move.goto_next_start('@class.outer', 'textobjects') end, { desc = 'Next class start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[[', function() move.goto_previous_start('@class.outer', 'textobjects') end, { desc = 'Previous class start' })
end

-- ============================================================
-- SECTION 8C: JAVA TESTING
-- Keybindings that run surefire in a terminal split - the same command CI runs
-- ============================================================
do
  local mvn = vim.fn.executable 'mvnd' == 1 and 'mvnd' or 'mvn'

  ---@type { cmd: string[], cwd: string } | nil
  local last_run

  ---@type integer | nil window reused across runs so repeated tests don't stack splits
  local test_win

  ---@type fun() re-run the previous maven command; forward-declared so the terminal buffer can map it
  local rerun_last

  ---@param cmd string[]
  ---@param cwd string
  local function run_in_split(cmd, cwd)
    last_run = { cmd = cmd, cwd = cwd }
    local origin_win = vim.api.nvim_get_current_win()
    local prev_buf
    if test_win and vim.api.nvim_win_is_valid(test_win) then
      prev_buf = vim.api.nvim_win_get_buf(test_win)
      vim.api.nvim_set_current_win(test_win)
      vim.cmd.enew()
    else
      vim.cmd 'botright 20new'
      test_win = vim.api.nvim_get_current_win()
    end
    vim.fn.jobstart(cmd, { term = true, cwd = cwd })
    -- The other test maps are java-buffer-local, so give the split its own rerun map
    vim.keymap.set('n', '<leader>tl', rerun_last, { buffer = true, desc = 'mvn test re-run [L]ast' })
    vim.cmd 'normal! G' -- park the terminal cursor on the last line so the window follows output
    -- Drop the previous run's buffer (force also stops its job if still running)
    if prev_buf and vim.api.nvim_buf_is_valid(prev_buf) then vim.api.nvim_buf_delete(prev_buf, { force = true }) end
    -- Keep editing where you were - unless the run was triggered from the test split itself
    if origin_win ~= test_win and vim.api.nvim_win_is_valid(origin_win) then vim.api.nvim_set_current_win(origin_win) end
  end

  rerun_last = function()
    if not last_run then
      vim.notify('No previous test run', vim.log.levels.WARN)
      return
    end
    run_in_split(last_run.cmd, last_run.cwd)
  end

  -- Name of the innermost method containing the cursor, via treesitter
  ---@return string | nil
  local function enclosing_method()
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if not ok or not parser then return nil end
    parser:parse() -- ensure the tree exists; drawing normally triggers this, but not always (e.g. right after opening)
    local node = vim.treesitter.get_node()
    while node do
      if node:type() == 'method_declaration' then
        local name_node = node:field('name')[1]
        return name_node and vim.treesitter.get_node_text(name_node, 0) or nil
      end
      node = node:parent()
    end
  end

  -- Run `mvn test` in the buffer's module (nearest pom.xml), optionally
  -- restricted to a surefire selector ("Class" or "Class#method").
  ---@param selector string | nil
  local function run_test(selector)
    local module_dir = vim.fs.root(0, 'pom.xml')
    if not module_dir then
      vim.notify('No pom.xml found above ' .. vim.api.nvim_buf_get_name(0), vim.log.levels.ERROR)
      return
    end
    local cmd = { mvn, 'test' }
    if selector then table.insert(cmd, '-Dtest=' .. selector) end
    run_in_split(cmd, module_dir)
  end

  -- Keymaps are java-only: buffer-local, set on FileType (plus <leader>tl in the test split above)
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'java',
    group = vim.api.nvim_create_augroup('java-test-keymaps', { clear = true }),
    callback = function(event)
      local map = function(keys, fn, desc) vim.keymap.set('n', keys, fn, { buffer = event.buf, desc = desc }) end

      map('<leader>tt', function()
        local method = enclosing_method()
        if not method then
          vim.notify('No enclosing method found', vim.log.levels.WARN)
          return
        end
        run_test(vim.fn.expand '%:t:r' .. '#' .. method)
      end, 'mvn test nearest [T]est method')

      map('<leader>tf', function() run_test(vim.fn.expand '%:t:r') end, 'mvn test current [F]ile')
      map('<leader>ta', function() run_test(nil) end, 'mvn test [A]ll in module')
      map('<leader>tl', rerun_last, 'mvn test re-run [L]ast')
    end,
  })
end

-- ============================================================
-- SECTION 8D: JAVA DEBUGGING
-- nvim-dap driving java-debug inside jdtls, launching from the IntelliJ run configs our repos ship
-- ============================================================
do
  vim.pack.add {
    gh 'mfussenegger/nvim-dap',
    { src = gh 'igorlfs/nvim-dap-view', version = vim.version.range '1.*' },
  }
  local dap = require 'dap'
  local dapview = require 'dap-view'

  -- nvim-dap's default signs are letters in SignColumn gray and the stopped line uses debugPC, which
  -- tokyonight makes nearly invisible. DapStoppedLine is tokyonight's amber tint meant for this; the
  -- link is only a fallback for colorschemes that don't define it.
  vim.api.nvim_set_hl(0, 'DapStoppedLine', { default = true, link = 'Visual' })
  vim.fn.sign_define('DapStopped', { text = '→', texthl = 'DiagnosticWarn', linehl = 'DapStoppedLine', numhl = 'DiagnosticWarn' })
  vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
  vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticError' })
  vim.fn.sign_define('DapBreakpointRejected', { text = '○', texthl = 'Comment' })

  -- One tabbed window (switch views with the letter in its winbar, g? for keymaps) plus a console window
  -- for the launched process; dap-view sets terminal_win_cmd itself, so none here.
  -- keep_terminal: open on session start, close the views when it ends but keep the console. A Dropwizard
  -- app that dies during startup prints its stack trace there, so it must survive the session.
  -- :DapViewClose! clears it (<leader>du reopens the views first, then closes everything).
  dapview.setup {
    auto_toggle = 'keep_terminal',
    -- Console on the right puts the views bottom-left, under where the cursor usually is in code, so <C-j>
    -- lands there in one move
    windows = { terminal = { position = 'right' } },
    -- Variable values as virtual text while stopped (inline, right after the variable name)
    virtual_text = { enabled = true },
  }

  -- Where to show the stopped line. Vim's default 'uselast' falls back to the previous window when focus is
  -- in a non-file window (e.g. the console); if that's dap-view's window it fails with E1513 (winfixbuf),
  -- or if it's the console it replaces the console. Prefer a window already showing the file instead.
  dap.defaults.fallback.switchbuf = 'usevisible,useopen,uselast'

  -- nvim-dap also reads .vscode/launch.json by default. Ours are stale IntelliJ mirrors and not even
  -- valid JSON for its strict parser, so only the .run configs below are offered.
  dap.providers.configs['dap.launch.json'] = nil

  -- [[ IntelliJ run configurations as launch configs ]]
  -- Every Java repo ships `.run/*.run.xml` Application configs, and IntelliJ is where the team maintains
  -- them. Rather than mirror them in launch.json, read them on every `dap.continue()` so edits and new
  -- configs show up without a reload. Across ~240 configs in the workspace java-debug only needs six
  -- fields; plugin extension blocks (AWS toolkit "current connection", EnvFile, coverage) are ignored,
  -- so AWS credentials must come from the shell.
  local JDK11 = '/Library/Java/JavaVirtualMachines/temurin-11.jdk/Contents/Home'

  ---@param s string
  ---@return string
  local function xml_unescape(s) return (s:gsub('&quot;', '"'):gsub('&lt;', '<'):gsub('&gt;', '>'):gsub('&amp;', '&')) end

  ---@param path string absolute path to a .run.xml file
  ---@param root string repo root: IntelliJ's $PROJECT_DIR$ and its default working directory
  ---@return table | nil nvim-dap launch config, nil for non-Application configs (JUnit, Python, ...)
  local function parse_run_xml(path, root)
    local xml = table.concat(vim.fn.readfile(path), '\n')
    if not xml:find('type="Application"', 1, true) then return nil end
    local root_repl = root:gsub('%%', '%%%%')
    local function expand(v) return (xml_unescape(v):gsub('%$PROJECT_DIR%$', root_repl)) end
    local function option(name)
      local v = xml:match('<option name="' .. name .. '" value="([^"]*)"')
      return v and expand(v) or nil
    end
    local env = {}
    for k, v in xml:gmatch '<env name="([^"]*)" value="([^"]*)"' do
      env[k] = expand(v)
    end
    -- ALTERNATIVE_JRE_PATH is an IntelliJ SDK name: "11", "temurin-11", "corretto-11", or a full path
    local jre = option 'ALTERNATIVE_JRE_PATH'
    return {
      type = 'java',
      request = 'launch',
      name = xml:match '<configuration [^>]-name="([^"]*)"',
      mainClass = option 'MAIN_CLASS_NAME',
      projectName = xml:match '<module name="([^"]*)"', -- IntelliJ module name == Maven artifactId == jdtls project name
      args = option 'PROGRAM_PARAMETERS' or '',
      env = env,
      cwd = option 'WORKING_DIRECTORY' or root,
      javaExec = (jre and jre:find('11', 1, true)) and JDK11 .. '/bin/java' or nil,
    }
  end

  dap.providers.configs['intellij-run'] = function(bufnr)
    if vim.bo[bufnr].filetype ~= 'java' then return {} end
    local root = vim.fs.root(bufnr, { '.git', 'mvnw', 'gradlew' }) or vim.fn.getcwd()
    local configs = {}
    for _, path in ipairs(vim.fn.glob(root .. '/.run/*.run.xml', true, true)) do
      local config = parse_run_xml(path, root)
      if config then table.insert(configs, config) end
    end
    return configs
  end

  local map = function(keys, fn, desc) vim.keymap.set('n', keys, fn, { desc = desc }) end
  map('<leader>dc', dap.continue, 'Debug: [C]ontinue, or pick a run config')
  map('<leader>dl', dap.run_last, 'Debug: re-run [L]ast config')
  map('<leader>dq', dap.terminate, 'Debug: [Q]uit session')
  map('<leader>db', dap.toggle_breakpoint, 'Debug: toggle [B]reakpoint')
  map('<leader>dB', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, 'Debug: conditional [B]reakpoint')
  map('<leader>di', dap.step_into, 'Debug: step [I]nto')
  map('<leader>do', dap.step_over, 'Debug: step [O]ver')
  map('<leader>dO', dap.step_out, 'Debug: step [O]ut')
  -- true: closing also hides the console window, not just the views
  map('<leader>du', function() dapview.toggle(true) end, 'Debug: toggle [U]I')
  -- No expression: word under cursor in normal mode, the selection in visual. enter = true focuses the
  -- float so objects can be expanded; q closes it.
  vim.keymap.set({ 'n', 'v' }, '<leader>de', function() dapview.hover(nil, true) end, { desc = 'Debug: [E]valuate under cursor' })
end

-- ============================================================
-- SECTION 9: OPTIONAL EXAMPLES / NEXT STEPS
-- kickstart.plugins.* examples
-- ============================================================
do
  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug'
  -- require 'kickstart.plugins.indent_line'
  -- require 'kickstart.plugins.lint'
  require 'kickstart.plugins.autopairs'
  -- require 'kickstart.plugins.neo-tree'
  require 'kickstart.plugins.gitsigns' -- adds gitsigns recommended keymaps

  -- NOTE: You can add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  -- require 'custom.plugins'
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
