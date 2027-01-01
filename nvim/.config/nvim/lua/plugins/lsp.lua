-- LSP + completion. Mason auto-installs the language servers listed below.
-- Add a server by adding a key to the `servers` table; tools install on next launch.

return {
  -- LSP configuration + Mason package manager for language servers
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Modern defaults
          map('gd', vim.lsp.buf.definition,      'goto definition')
          map('gD', vim.lsp.buf.declaration,     'goto declaration')
          map('gr', vim.lsp.buf.references,      'references')
          map('gi', vim.lsp.buf.implementation,  'goto implementation')
          map('gy', vim.lsp.buf.type_definition, 'goto type definition')
          map('K',  vim.lsp.buf.hover,           'hover docs')
          -- Signature help in insert mode only; <C-k> is tmux-up in normal mode
          map('<C-k>', vim.lsp.buf.signature_help, 'signature help', 'i')

          -- NvChad-style aliases (muscle memory)
          map('<leader>ca', vim.lsp.buf.code_action, 'code action', { 'n', 'x' })
          map('<leader>ra', vim.lsp.buf.rename,      'rename symbol')
          map('<leader>gd', vim.lsp.buf.definition,  'goto definition')
          map('<leader>gr', vim.lsp.buf.references,  'references')

          -- Kickstart originals (still here so you can pick whichever sticks)
          map('grn', vim.lsp.buf.rename, 'rename')
          map('gra', vim.lsp.buf.code_action, 'code action', { 'n', 'x' })
          map('grD', vim.lsp.buf.declaration, 'goto declaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/documentHighlight', event.buf) then
            local hl = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf, group = hl, callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf, group = hl, callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(e2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds({ group = 'lsp-highlight', buffer = e2.buf })
              end,
            })
          end

          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, 'toggle inlay hints')
          end
        end,
      })

      local servers = {
        lua_ls = {
          settings = { Lua = { format = { enable = false } } },
        },
        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = 'basic',
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = 'openFilesOnly',
              },
            },
          },
        },
        ruff = {},
        rust_analyzer = {
          settings = {
            ['rust-analyzer'] = {
              cargo = { allFeatures = true },
              checkOnSave = { command = 'clippy' },
            },
          },
        },
        ts_ls = {},
        eslint = {},
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              staticcheck = true,
              usePlaceholders = true,
              analyses = { unusedparams = true, shadow = true },
              hints = { parameterNames = true, assignVariableTypes = true },
            },
          },
        },
      }

      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',     -- Lua formatter
        'prettier',   -- JS/TS/JSON/Markdown formatter
        'prettierd',  -- prettier daemon (faster)
        'goimports',  -- Go imports + gofmt
        'gofumpt',    -- stricter gofmt
      })
      require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end

      -- 6502 assembly. Mason builds this one with cargo, so install the ready-made
      -- program from https://github.com/bergercookie/asm-lsp/releases into ~/.local/bin.
      if vim.fn.executable('asm-lsp') == 1 then
        vim.lsp.config('asm_lsp', { filetypes = { 'ca65' }, root_markers = { '.asm-lsp.toml' } })
        vim.lsp.enable('asm_lsp')
      end
    end,
  },

  -- Autocompletion engine
  {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          if vim.fn.has('win32') == 1 or vim.fn.executable('make') == 0 then return end
          return 'make install_jsregexp'
        end)(),
        opts = {},
      },
    },
    opts = {
      keymap = { preset = 'default' },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets' },
        per_filetype = { ca65 = { 'lsp', 'path', 'snippets', 'buffer' } },
      },
      snippets = { preset = 'luasnip' },
      fuzzy = { implementation = 'lua' },
      signature = { enabled = true },
    },
  },
}
