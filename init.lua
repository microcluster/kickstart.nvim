-- =============================================================================
-- init.lua — Kickstart personalizzato
-- Basato su kickstart.nvim, adattato per progetto PHP/HTML/CSS/JS/Python
-- =============================================================================

-- [[ Leader key ]]
-- DEVE essere definita PRIMA del caricamento dei plugin,
-- altrimenti i plugin registrano i keymaps con il leader sbagliato.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Imposta a true se hai un Nerd Font installato e selezionato nel terminale.
-- I Nerd Font aggiungono icone speciali (file, git, LSP...) all'interfaccia.
vim.g.have_nerd_font = true

-- =============================================================================
-- [[ Opzioni base ]]
-- vim.o è l'API Lua per le opzioni di Neovim (equivale a :set in VimScript).
-- =============================================================================

vim.o.number = true -- numeri di riga
vim.o.relativenumber = true -- numeri relativi (utili per motion come 5j, 3k)
vim.o.mouse = 'a' -- mouse abilitato in tutte le modalità
vim.o.showmode = false -- la modalità è già nella statusline (mini.statusline)
vim.o.breakindent = true -- le righe a capo mantengono l'indentazione
vim.o.undofile = true -- undo persistente: sopravvive alla chiusura del file
vim.o.ignorecase = true -- ricerca case-insensitive...
vim.o.smartcase = true -- ...a meno che non usi maiuscole esplicitamente
vim.o.signcolumn = 'yes' -- colonna segni sempre visibile (LSP, git...)
vim.o.updatetime = 250 -- ms di inattività prima di triggerare CursorHold
vim.o.timeoutlen = 300 -- ms di attesa per sequenze di tasti (es. <leader>ff)
vim.o.splitright = true -- :vsplit apre a destra
vim.o.splitbelow = true -- :split apre in basso
vim.o.inccommand = 'split' -- anteprima live delle sostituzioni con :s/.../.../
vim.o.cursorline = true -- evidenzia la riga del cursore
vim.o.scrolloff = 10 -- mantiene almeno 10 righe visibili sopra/sotto il cursore
vim.o.confirm = true -- chiede conferma invece di fallire su buffer non salvati

-- Caratteri speciali visibili in editor (tab, spazi finali, non-breaking space).
-- vim.opt (con punto) è preferibile a vim.o quando si lavora con tabelle/liste.
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Sincronizza clipboard di Neovim con quella di sistema (X11/Wayland).
-- Usato con vim.schedule per non rallentare lo startup.
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

-- =============================================================================
-- [[ Keymaps base ]]
-- vim.keymap.set(modo, tasto, azione, opzioni)
-- 'n' = normal | 'i' = insert | 'v' = visual | 't' = terminal
-- =============================================================================

-- Pulisce l'evidenziazione della ricerca con Esc in modalità normal
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Naviga tra le finestre split con Ctrl+hjkl
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Finestra sinistra' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Finestra destra' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Finestra sotto' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Finestra sopra' })

-- Esce dal terminale integrato con Esc Esc (più intuitivo di <C-\><C-n>)
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Esci dal terminale' })

-- Lista diagnostiche nel quickfix di Neovim
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostica: quickfix list' })

-- =============================================================================
-- [[ Configurazione diagnostiche LSP ]]
-- Controlla come vengono visualizzati errori, warning e info dell'LSP.
-- =============================================================================

vim.diagnostic.config {
  update_in_insert = false, -- non aggiornare le diagnostiche mentre si digita
  severity_sort = true, -- ordina per gravità (errori prima dei warning)
  float = {
    border = 'rounded', -- bordo arrotondato nel popup dell'errore
    source = 'if_many', -- mostra la fonte solo se ci sono più LSP attivi
  },
  underline = {
    severity = { min = vim.diagnostic.severity.WARN }, -- sottolinea da WARN in su
  },
  virtual_text = true, -- testo inline a fine riga
  virtual_lines = false, -- testo su riga separata (alternativa, più invasiva)
  jump = { float = true }, -- apre il float automaticamente con [d e ]d
}

-- =============================================================================
-- [[ Autocommand: evidenzia il testo copiato ]]
-- Un autocommand è un'azione che Neovim esegue automaticamente al verificarsi
-- di un evento. TextYankPost si triggera subito dopo ogni yank (copia).
-- =============================================================================

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Evidenzia testo copiato',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- =============================================================================
-- [[ Bootstrap lazy.nvim ]]
-- lazy.nvim è il plugin manager. Se non è ancora installato, questo blocco
-- lo scarica da GitHub con git clone nella directory dati di Neovim.
-- Dopo il clone, viene aggiunto al runtimepath così Lua può trovarlo.
-- =============================================================================

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
-- stdpath('data') su Linux = ~/.local/share/nvim
-- lazy.nvim sarà in: ~/.local/share/nvim/lazy/lazy.nvim

if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    '--branch=stable',
    lazyrepo,
    lazypath,
  }
  if vim.v.shell_error ~= 0 then error('Errore nel clone di lazy.nvim:\n' .. out) end
end

vim.opt.rtp:prepend(lazypath)

-- =============================================================================
-- [[ Plugin ]]
-- Ogni tabella è un plugin. lazy.nvim gestisce installazione e aggiornamenti.
-- :Lazy        → apre l'interfaccia di gestione
-- :Lazy update → aggiorna tutti i plugin
-- =============================================================================

require('lazy').setup({

  -- ---------------------------------------------------------------------------
  -- Indentazione automatica: rileva il tipo di indentazione dal file aperto
  -- (tab vs spazi, larghezza) senza configurazione manuale per ogni progetto.
  -- ---------------------------------------------------------------------------
  { 'NMAC427/guess-indent.nvim', opts = {} },

  -- ---------------------------------------------------------------------------
  -- Git: mostra le modifiche nella colonna segni (aggiunto, modificato, rimosso)
  -- ---------------------------------------------------------------------------
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- which-key: mostra i keymaps disponibili dopo aver premuto il leader.
  -- Utilissimo finché non hai memorizzato tutte le scorciatoie.
  -- ---------------------------------------------------------------------------
  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      spec = {
        { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
        { '<leader>d', group = '[D]ebug' },
        { 'gr', group = 'LSP Actions', mode = { 'n' } },
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- Telescope: fuzzy finder per file, testo, buffer, LSP symbols e molto altro.
  -- telescope-fzf-native: algoritmo di ricerca in C, molto più veloce del Lua nativo.
  -- telescope-ui-select: usa Telescope come UI per le code action LSP.
  -- nvim-web-devicons: icone file (richiede Nerd Font).
  -- ---------------------------------------------------------------------------
  {
    'nvim-telescope/telescope.nvim',
    enabled = true,
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function() return vim.fn.executable 'make' == 1 end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      require('telescope').setup {
        extensions = {
          ['ui-select'] = { require('telescope.themes').get_dropdown() },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      local builtin = require 'telescope.builtin'

      -- Ricerca file e testo
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch [G]rep nel progetto' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch parola corrente' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch file recenti' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = 'Buffer aperti' })

      -- Ricerca in Neovim stesso
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostiche' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]iprendi' })
      vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]omandi' })
      vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim config' })

      -- Ricerca fuzzy nel buffer corrente (tema dropdown)
      vim.keymap.set(
        'n',
        '<leader>/',
        function()
          builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
            winblend = 10,
            previewer = false,
          })
        end,
        { desc = '[/] Cerca nel buffer corrente' }
      )

      -- Grep solo nei buffer aperti
      vim.keymap.set(
        'n',
        '<leader>s/',
        function() builtin.live_grep { grep_open_files = true, prompt_title = 'Grep nei buffer aperti' } end,
        { desc = '[S]earch [/] nei buffer aperti' }
      )

      -- Keymaps LSP via Telescope (attivi solo quando un LSP è collegato al buffer)
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf
          vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]iferimenti' })
          vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementazione' })
          vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinizione' })
          vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Simboli nel documento' })
          vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = 'Simboli nel workspace' })
          vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto tipo' })
        end,
      })
    end,
  },

  -- ---------------------------------------------------------------------------
  -- LSP: Language Server Protocol
  --
  -- nvim-lspconfig        → configurazioni predefinite per ogni server LSP
  -- mason.nvim            → installa server LSP e tool dentro Neovim
  -- mason-lspconfig       → collega mason a nvim-lspconfig
  -- mason-tool-installer  → installa tool non-LSP (formatter, linter)
  -- fidget.nvim           → mostra lo stato di caricamento LSP in basso a destra
  -- ---------------------------------------------------------------------------
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      -- Questo autocommand si esegue ogni volta che un LSP si aggancia a un buffer.
      -- È il posto giusto per i keymaps LSP: così esistono solo nei buffer
      -- dove un server è effettivamente attivo.
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- Helper locale: evita di ripetere { buffer = ..., desc = ... }
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('grn', vim.lsp.buf.rename, '[R]inomina simbolo')
          map('gra', vim.lsp.buf.code_action, 'Code [A]ction', { 'n', 'x' })
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]ichiarazione')

          -- Evidenzia i riferimenti alla parola sotto il cursore quando ci si ferma
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/documentHighlight', event.buf) then
            local hl_group = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = hl_group,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = hl_group,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(ev)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = ev.buf }
              end,
            })
          end

          -- Toggle inlay hints (mostra il tipo inferito delle variabili inline)
          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- -----------------------------------------------------------------------
      -- Tabella dei server LSP da installare e configurare.
      -- Ogni chiave è il nome del server (come lo conosce mason-lspconfig).
      -- Il valore è la configurazione da passare al server ({} = default).
      --
      -- FIX: rimosso 'stylua' che era qui per errore (è un formatter, non LSP).
      -- FIX: aggiunti intelephense, html, cssls, ts_ls, pyright
      --      che erano tutti commentati → nessun LSP era attivo sul progetto.
      -- -----------------------------------------------------------------------
      local servers = {

        -- PHP: standard de facto. La versione gratuita è già completa.
        intelephense = {},

        -- HTML, CSS, JS: server ufficiali Microsoft, installati via Mason.
        html = {},
        cssls = {},
        ts_ls = {}, -- TypeScript Language Server (funziona anche per JS puro)

        -- Python
        pyright = {},

        -- Lua: configurazione speciale per riconoscere l'API di Neovim (vim.*)
        lua_ls = {
          on_init = function(client)
            client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

            if client.workspace_folders then
              local path = client.workspace_folders[1].name
              if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
            end
            client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
              runtime = {
                version = 'LuaJIT',
                path = { 'lua/?.lua', 'lua/?/init.lua' },
              },
              workspace = {
                checkThirdParty = false,
                library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
                  '${3rd}/luv/library',
                  '${3rd}/busted/library',
                }),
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

      -- -----------------------------------------------------------------------
      -- mason-tool-installer: installa automaticamente tutto ciò che serve.
      -- vim.tbl_keys(servers) estrae i nomi degli LSP dalla tabella sopra.
      -- vim.list_extend aggiunge i formatter che NON sono server LSP.
      --
      -- FIX: aggiunto stylua, black, php-cs-fixer, prettier che prima mancavano
      -- e quindi non venivano mai installati automaticamente da Mason.
      -- -----------------------------------------------------------------------
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- formatter per Lua
        'black', -- formatter per Python
        'php-cs-fixer', -- formatter per PHP (segue PSR-12 per default)
        'prettier', -- formatter per HTML, CSS, JavaScript
        -- linters
        'phpstan',
        'eslint_d',
        'stylelint',
        'ruff',
      })

      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Configura e abilita ogni server con la nuova API Neovim 0.11+
      -- (vim.lsp.config + vim.lsp.enable sostituisce lspconfig.server.setup())
      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },

  -- ---------------------------------------------------------------------------
  -- conform.nvim: formattazione del codice al salvataggio.
  -- Supporta più formatter per filetype e usa l'LSP come fallback se nessun
  -- formatter esterno è configurato per quel tipo di file.
  -- ---------------------------------------------------------------------------
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' }, -- si carica solo prima del primo salvataggio
    cmd = { 'ConformInfo' }, -- :ConformInfo mostra i formatter attivi nel buffer
    keys = {
      {
        '<leader>f',
        function() require('conform').format { async = true } end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    formatters = {
      prettier = {
        command = '/home/andrea/.nvm/versions/node/v25.8.2/bin/prettier',
        args = { '--write', '$FILENAME' },
        stdin = false,
      },
    },
    opts = {
      notify_on_error = false,

      -- format_on_save: eseguita ad ogni :w
      -- lsp_format = 'fallback': usa formatter esterno se c'è, altrimenti LSP.
      format_on_save = function(bufnr)
        -- Disabilita formattazione automatica per C/C++ (stile non standardizzato)
        local disable_filetypes = { c = true, cpp = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
        return { timeout_ms = 2000, lsp_format = 'fallback' }
      end,

      -- Associa ogni filetype al proprio formatter.
      -- La chiave è il filetype di Neovim (:set ft? per verificarlo),
      -- NON l'estensione del file.
      --
      -- FIX: corretto 'js' → 'javascript'
      -- Il filetype Neovim è 'javascript', non 'js'. Con 'js' prettier
      -- non veniva mai eseguito sui file .js (nessun errore, silenzio totale).
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'black' },
        php = { 'php_cs_fixer' },
        html = { 'prettier' },
        css = { 'stylelint', 'prettier' },
        javascript = { 'prettier' }, -- FIX: era 'js'
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- blink.cmp: autocompletamento moderno e veloce (alternativa a nvim-cmp).
  -- Sorgenti: LSP, path del filesystem, snippet (LuaSnip).
  -- Keymap preset 'default': <C-y> accetta, <C-e> chiude, <C-n>/<C-p> naviga.
  -- ---------------------------------------------------------------------------
  {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then return end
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
      sources = { default = { 'lsp', 'path', 'snippets' } },
      snippets = { preset = 'luasnip' },
      fuzzy = { implementation = 'lua' },
      signature = { enabled = true }, -- firma della funzione mentre scrivi i parametri
    },
  },

  -- ---------------------------------------------------------------------------
  -- Gruvbox Dark: colorscheme unico, sempre attivo.
  --
  -- Scelta motivata: la palette calda e neutra (sfondo #282828) garantisce
  -- leggibilità stabile su display con calibrazioni diverse, senza la
  -- sensibilità alla temperatura colore del pannello che aveva Solarized.
  --
  -- contrast accetta tre valori:
  --   "hard"   → sfondo #1D2021 (quasi nero, contrasto massimo)
  --   "medium" → sfondo #282828 (Standard — scelto per equilibrio comfort/contrasto)
  --   "soft"   → sfondo #32302F (leggermente più chiaro, più morbido)
  --
  -- lazy = false e priority = 1000 assicurano che il tema venga caricato
  -- per primo, prima di qualsiasi altro plugin che dipende dai colori.
  -- ---------------------------------------------------------------------------
  {
    'ellisonleao/gruvbox.nvim',
    lazy     = false,
    priority = 1000,
    opts = {
      contrast = 'medium', -- "hard" | "medium" | "soft"
    },
    config = function(_, opts)
      require('gruvbox').setup(opts)
      vim.o.background = 'dark'
      vim.cmd.colorscheme 'gruvbox'
    end,
  },

  -- ---------------------------------------------------------------------------
  -- todo-comments: evidenzia tag nei commenti (TODO, FIXME, NOTE, WARN, HACK...)
  -- ---------------------------------------------------------------------------
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },

  -- ---------------------------------------------------------------------------
  -- mini.nvim: collezione di micro-plugin indipendenti. Usiamo tre moduli:
  --   mini.ai        → text objects avanzati (va), yi", ci'...)
  --   mini.surround  → gestione delimitatori (saiw), sd', sr)'...)
  --   mini.statusline → statusline minimale, mostra modo/file/posizione
  -- ---------------------------------------------------------------------------
  {
    'nvim-mini/mini.nvim',
    config = function()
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

      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function() return '%2l:%-2v / %L' end
    end,
  },

  -- ---------------------------------------------------------------------------
  -- Treesitter: parsing sintattico reale del codice.
  -- Garantisce syntax highlighting preciso, indentazione corretta e text objects
  -- che capiscono la struttura del linguaggio (non semplici regex).
  --
  -- FIX: aggiunti 'php', 'css', 'javascript', 'python' alla lista dei parser.
  -- Senza di essi Treesitter non colorava correttamente quei file.
  -- ---------------------------------------------------------------------------
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    branch = 'main',
    config = function()
      local parsers = {
        -- Parser di sistema (Neovim/Lua/Markdown)
        'bash',
        'c',
        'diff',
        'lua',
        'luadoc',
        'vim',
        'vimdoc',
        'query',
        'markdown',
        'markdown_inline',
        -- FIX: parser per il progetto (erano mancanti)
        'php',
        'html',
        'css',
        'javascript',
        'python',
      }
      require('nvim-treesitter').install(parsers)

      -- Prova ad attaccare il parser Treesitter al buffer corrente
      ---@param buf integer
      ---@param language string
      local function treesitter_try_attach(buf, language)
        if not vim.treesitter.language.add(language) then return end
        vim.treesitter.start(buf, language)

        -- enables treesitter based folds
        -- for more info on folds see `:help folds`
        -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        -- vim.wo.foldmethod = 'expr'

        -- check if treesitter indentation is available for this language, and if so enable it
        -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
        local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

        -- enables treesitter based indentation
        if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
      end

      -- Al cambio di filetype: installa il parser se disponibile, poi lo attiva
      local available_parsers = require('nvim-treesitter').get_available()
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local buf, filetype = args.buf, args.match
          local language = vim.treesitter.language.get_lang(filetype)
          if not language then return end

          local installed = require('nvim-treesitter').get_installed 'parsers'
          if vim.tbl_contains(installed, language) then
            treesitter_try_attach(buf, language)
          elseif vim.tbl_contains(available_parsers, language) then
            require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
          else
            treesitter_try_attach(buf, language)
          end
        end,
      })
    end,
  },

  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufWritePost', 'BufNewFile' },
    config = function()
      local lint = require 'lint'

      -- Associa ogni filetype al linter corrispondente
      lint.linters_by_ft = {
        php = { 'phpstan' },
        javascript = { 'eslint' },
        css = { 'stylelint' },
        python = { 'ruff' },
      }

      -- Esegui il linter automaticamente dopo il salvataggio
      -- e quando entri in un buffer già esistente
      vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
        callback = function() lint.try_lint() end,
      })
    end,
  },

  -- ---------------------------------------------------------------------------
  -- DAP — Debug Adapter Protocol
  --
  -- Il debug interattivo funziona con tre componenti:
  --   nvim-dap        → client DAP: gestisce sessioni, breakpoint, stepping
  --   nvim-dap-ui     → interfaccia grafica con pannelli variabili/stack/ecc.
  --   nvim-dap-python → helper che configura debugpy automaticamente
  --
  -- La catena di esecuzione è:
  --   nvim-dap  →  debugpy (adapter)  →  interprete Python del progetto
  --
  -- debugpy deve essere installato nel venv dedicato a Neovim:
  --   python3 -m venv ~/.venv/neovim-tools
  --   ~/.venv/neovim-tools/bin/pip install debugpy
  -- ---------------------------------------------------------------------------
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      -- nvim-dap-ui: pannelli grafici per variabili, stack, output, breakpoint.
      -- nvim-nio è una libreria per operazioni asincrone richiesta da dap-ui.
      {
        'rcarriga/nvim-dap-ui',
        dependencies = { 'nvim-neotest/nvim-nio' },
        config = function()
          local dap = require 'dap'
          local dapui = require 'dapui'

          dapui.setup()

          -- Apri/chiudi automaticamente i pannelli all'inizio e alla fine del debug.
          -- I listener sono callback agganciati agli eventi del ciclo di vita DAP.
          dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end
          dap.listeners.before.event_terminated['dapui_config'] = function() dapui.close() end
          dap.listeners.before.event_exited['dapui_config'] = function() dapui.close() end
        end,
      },

      -- nvim-dap-python: configura debugpy come adapter per Python.
      -- Passiamo il Python del venv dedicato, dove debugpy è installato.
      -- Nota: questo è il Python usato per LANCIARE debugpy, non per eseguire
      -- il tuo codice — quello dipende dall'ambiente attivo nel terminale.
      {
        'mfussenegger/nvim-dap-python',
        config = function() require('dap-python').setup(os.getenv 'HOME' .. '/.venv/neovim-tools/bin/python3', { env_file = '' }) end,
      },
    },

    -- Keymaps del debug, tutti sotto <leader>d
    config = function()
      local dap = require 'dap'

      -- Avvia il debug o riprende l'esecuzione dopo un breakpoint
      vim.keymap.set('n', '<leader>dc', dap.continue, { desc = '[D]ebug: avvia/[C]ontinua' })
      -- Step over: esegui la riga corrente, senza entrare nelle funzioni chiamate
      vim.keymap.set('n', '<leader>do', dap.step_over, { desc = '[D]ebug: step [O]ver' })
      -- Step into: entra dentro la funzione chiamata nella riga corrente
      vim.keymap.set('n', '<leader>di', dap.step_into, { desc = '[D]ebug: step [I]nto' })
      -- Step out: esci dalla funzione corrente e torna al chiamante
      vim.keymap.set('n', '<leader>dO', dap.step_out, { desc = '[D]ebug: step [O]ut' })
      -- Toggle breakpoint sulla riga corrente (metti se non c'è, togli se c'è)
      vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = '[D]ebug: toggle [B]reakpoint' })
      -- Breakpoint condizionale: si ferma solo se l'espressione è vera
      vim.keymap.set('n', '<leader>dB', function() dap.set_breakpoint(vim.fn.input 'Condizione: ') end, { desc = '[D]ebug: [B]reakpoint condizionale' })
      -- Termina la sessione di debug corrente
      vim.keymap.set('n', '<leader>dt', dap.terminate, { desc = '[D]ebug: [T]ermina' })
      -- Toggle manuale dell'interfaccia grafica (utile se si è chiusa per errore)
      vim.keymap.set('n', '<leader>du', function() require('dapui').toggle() end, { desc = '[D]ebug: toggle [U]I' })
    end,
  },

  -- ---------------------------------------------------------------------------
  -- Plugin aggiuntivi (file separati in lua/kickstart/plugins/)
  -- ---------------------------------------------------------------------------
  require 'kickstart.plugins.indent_line', -- guide di indentazione verticali
  require 'kickstart.plugins.autopairs', -- chiusura automatica di () [] {} "" ''
  require 'kickstart.plugins.gitsigns', -- keymaps aggiuntivi per gitsigns
}, {
  -- Opzioni di lazy.nvim
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
