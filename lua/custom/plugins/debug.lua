---@module 'lazy'
---@type LazySpec
return {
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
        config = function() require('dap-python').setup(os.getenv 'HOME' .. '/.venv/neovim-tools/bin/python3') end,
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
}
