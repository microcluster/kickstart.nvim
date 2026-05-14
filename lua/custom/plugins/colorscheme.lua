---@module 'lazy'
---@type LazySpec
return {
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
    lazy = false,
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
}
