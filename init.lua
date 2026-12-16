-- [[ Options, keymaps, autocmds ]]
do
  vim.loader.enable()

  -- Must be set before plugins load
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.mouse = 'a'
  -- The statusline shows the mode
  vim.o.showmode = false
  -- Scheduled because setting it can slow startup
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)
  vim.o.breakindent = true
  vim.o.undofile = true
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.signcolumn = 'yes'
  vim.o.updatetime = 250
  vim.o.timeoutlen = 300
  vim.o.splitright = true
  vim.o.splitbelow = true
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
  vim.o.inccommand = 'split'
  vim.o.cursorline = true
  vim.o.scrolloff = 10
  vim.o.confirm = true

  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  vim.diagnostic.config {
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },
    virtual_text = true,
    -- Open the float when jumping with [d and ]d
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

-- [[ Plugin build steps ]]
-- Run after vim.pack installs or updates a plugin. See `:help vim.pack-events`
do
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

  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name, kind = ev.data.spec.name, ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
      elseif name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
      end
    end,
  })
end

local function gh(repo) return 'https://github.com/' .. repo end

-- [[ UI and editing ]]
do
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

  vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
  require('gitsigns').setup {
    signs = {
      add = { text = '+' }, ---@diagnostic disable-line: missing-fields
      change = { text = '~' }, ---@diagnostic disable-line: missing-fields
      delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
      topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
      changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
    },
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      map('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal { ']c', bang = true }
        else
          gitsigns.nav_hunk 'next'
        end
      end, { desc = 'Jump to next git [c]hange' })

      map('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal { '[c', bang = true }
        else
          gitsigns.nav_hunk 'prev'
        end
      end, { desc = 'Jump to previous git [c]hange' })

      map('v', '<leader>hs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [s]tage hunk' })
      map('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [r]eset hunk' })
      map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
      map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
      map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
      map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
      map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
      map('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = 'git preview hunk [i]nline' })
      map('n', '<leader>hb', function() gitsigns.blame_line { full = true } end, { desc = 'git [b]lame line' })
      map('n', '<leader>hB', gitsigns.blame, { desc = 'git [B]lame drawer' })
      map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
      map('n', '<leader>hD', function() gitsigns.diffthis '~' end, { desc = 'git [D]iff against last commit' })
      map('n', '<leader>hQ', function() gitsigns.setqflist 'all' end, { desc = 'git hunk [Q]uickfix list (all files in repo)' })
      map('n', '<leader>hq', gitsigns.setqflist, { desc = 'git hunk [q]uickfix list (all changes in this file)' })
      map('n', '<leader>Tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line' })
      map('n', '<leader>Tw', gitsigns.toggle_word_diff, { desc = '[T]oggle git intra-line [w]ord diff' })
      map({ 'o', 'x' }, 'ih', gitsigns.select_hunk)
    end,
  }

  vim.pack.add { gh 'folke/which-key.nvim' }
  require('which-key').setup {
    delay = 0,
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]est' },
      { '<leader>d', group = '[D]ebug' },
      { '<leader>T', group = '[T]oggle' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
    },
  }

  vim.pack.add { gh 'folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup { styles = { comments = { italic = false } } }
  vim.cmd.colorscheme 'tokyonight-night'

  vim.pack.add { gh 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = false }

  vim.pack.add { gh 'nvim-mini/mini.nvim' }
  require('mini.icons').setup()
  -- For plugins that expect nvim-web-devicons (telescope, oil)
  MiniIcons.mock_nvim_web_devicons()
  require('mini.ai').setup {
    -- an/in are Neovim's treesitter incremental selection, see `:help treesitter-incremental-selection`
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }
  require('mini.surround').setup()
  require('mini.pairs').setup()
  local statusline = require 'mini.statusline'
  statusline.setup()
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  vim.pack.add { gh 'stevearc/oil.nvim' }
  require('oil').setup {
    -- oil defaults to signcolumn=no and the window-local value can stick to the window
    -- after opening a file, hiding gitsigns signs; keep it at our global 'yes'
    win_options = { signcolumn = 'yes' },
  }
  vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })
end

-- [[ Telescope ]]
do
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim') end
  vim.pack.add(telescope_plugins)

  require('telescope').setup {
    defaults = {
      path_display = { 'filename_first' },
      layout_strategy = 'flex',
      layout_config = {
        flex = { flip_columns = 120 },
        vertical = { preview_cutoff = 20 },
      },
    },
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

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
  vim.keymap.set(
    'n',
    '<leader>/',
    function() builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown { winblend = 10, previewer = false }) end,
    { desc = '[/] Fuzzily search in current buffer' }
  )
  vim.keymap.set(
    'n',
    '<leader>s/',
    function() builtin.live_grep { grep_open_files = true, prompt_title = 'Live Grep in Open Files' } end,
    { desc = '[S]earch [/] in Open Files' }
  )
  vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf
      vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })
      vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })
      vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })
      vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = 'Open Workspace Symbols' })
      vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
    end,
  })
end

-- [[ LSP ]]
do
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- Highlight references of the word under the cursor while it rests there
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

      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>Th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  ---@type table<string, vim.lsp.Config>
  local servers = {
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

    -- TypeScript: both servers are installed; which one attaches is decided per project below.
    tsc = {}, -- TypeScript 7's built-in language server (Mason package: tsc)
    ts_ls = {}, -- typescript-language-server, for projects pinned to TypeScript < 7
    eslint = {}, -- only attaches in projects with an ESLint config
    jsonls = {},
    sourcekit = {}, -- Swift via Xcode's sourcekit-lsp; roots at buildServer.json so xcode-build-server supplies flags

    stylua = {},

    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- stylua formats Lua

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
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false },
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
  }

  -- Mason puts its bin on PATH. On a new machine, install with
  --   :MasonInstall pyright tsc typescript-language-server eslint-lsp json-lsp lua-language-server stylua prettierd java-debug-adapter
  -- jdtls comes from Homebrew, rust-analyzer from rustup, and sourcekit-lsp from Xcode.
  require('mason').setup {}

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
      -- jdtls instance must own every module, or cross-module requests fail with
      -- "Given URI does not belong to any Java project".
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
            -- Limit workspace symbols, references, and call hierarchy to project sources. With the default
            -- (`all`), short workspace-symbol queries also match every type in the Maven JARs and JDK.
            search = { scope = 'projectOnly' },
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
end

-- [[ Formatting ]]
do
  vim.pack.add { gh 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = false,
    format_on_save = function(bufnr)
      local disable_filetypes = { java = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
      return { timeout_ms = 500 }
    end,
    default_format_opts = {
      lsp_format = 'fallback',
    },
    formatters_by_ft = {
      java = { 'spotless' },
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

-- [[ Completion ]]
do
  vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
  require('blink.cmp').setup {
    -- LSP snippets expand through the built-in vim.snippet
    sources = { default = { 'lsp', 'path' } },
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

-- [[ Treesitter ]]
do
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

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
    'swift',
    'toml',
  }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- The buffer might be gone by the time an install completes
    if not vim.api.nvim_buf_is_valid(buf) then return end
    if not vim.treesitter.language.add(language) then return end

    vim.treesitter.start(buf, language)

    if vim.treesitter.query.get(language, 'indents') ~= nil then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- Auto-install parsers nvim-treesitter knows about, then attach
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- The parser might exist without coming from nvim-treesitter
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- [[ Java testing ]]
-- Keybindings that run surefire in a terminal split - the same command CI runs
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

-- [[ Java debugging ]]
-- nvim-dap driving java-debug inside jdtls, launching from the IntelliJ run configs our repos ship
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
    -- Console on the right puts the views bottom-left, under where the cursor usually is in code, so <C-w>j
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
