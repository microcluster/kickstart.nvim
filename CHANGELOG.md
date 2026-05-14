# CHANGELOG — Fork personale di kickstart.nvim

Fork di [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim),
adattato per un progetto PHP/backend + HTML/CSS/JS/Python su Debian/KDE.

---

## [Attuale] — Personalizzazioni sul fork

### Problema risolto: ambiente Debian

Durante il setup su Debian, i parser Treesitter non venivano compilati.

**Causa:** un audit di sicurezza Lynis (raccomandazione `HRDN-7222`) aveva
ristretto i permessi del binario `gcc-14` a `-rwx------`, rendendolo
inaccessibile ai processi di compilazione.

**Diagnosi:** `dpkg --verify` ha confermato che era l'unico binario con
permessi alterati rispetto al pacchetto originale.

**Soluzione:** ripristino manuale dei permessi corretti su `gcc-14`.

**Nota su `tree-sitter-cli`:** installato via `npm` (Node.js già presente
con nvm) anziché via `apt` (versione obsoleta) o `cargo` (avrebbe
introdotto la toolchain Rust come dipendenza di sistema).

---

### LSP: server attivati

In kickstart i server per il progetto erano commentati, quindi nessun LSP
era effettivamente attivo. Aggiunti e abilitati:

- `intelephense` — PHP
- `html` — HTML
- `cssls` — CSS
- `ts_ls` — JavaScript (e TypeScript)
- `pyright` — Python

Mantenuto `lua_ls` con la configurazione speciale per riconoscere l'API
di Neovim (`vim.*`).

**Fix:** rimosso `stylua` dalla tabella dei server LSP, dove era finito per
errore. `stylua` è un formatter, non un Language Server, e va nella lista
di `mason-tool-installer`.

---

### LSP: API Neovim 0.11+

Sostituita la vecchia chiamata `lspconfig.server.setup()` con la nuova API:

```lua
vim.lsp.config(name, server)
vim.lsp.enable(name)
```

Più diretta e non richiede di passare per `nvim-lspconfig` per ogni server.

---

### Formatter e linter: aggiunti e corretti

**Formatter aggiunti** a `mason-tool-installer` (prima mancavano e non
venivano mai installati automaticamente):

- `stylua` — Lua
- `black` — Python
- `php-cs-fixer` — PHP (segue PSR-12)
- `prettier` — HTML, CSS, JavaScript

**Linter aggiunti:**

- `phpstan` — PHP
- `eslint_d` — JavaScript
- `stylelint` — CSS
- `ruff` — Python

**Aggiunto `nvim-lint`** per eseguire i linter automaticamente al
salvataggio (`BufWritePost`) e all'apertura del buffer (`BufReadPost`).

**Fix in `conform.nvim`:** corretto `'js'` → `'javascript'` nella tabella
`formatters_by_ft`. Il filetype Neovim è `javascript`, non `js`: con il
valore errato `prettier` non veniva mai eseguito sui file `.js` (nessun
errore, silenzio totale).

**Fix path di `prettier`:** percorso assoluto verso il binario installato
via nvm (`~/.nvm/versions/node/v25.8.2/bin/prettier`), necessario perché
il PATH di sistema non include automaticamente nvm durante i processi
figli di Neovim.

---

### Completamento: `nvim-cmp` → `blink.cmp`

Sostituito `nvim-cmp` con `blink.cmp`, alternativa più moderna e performante.
Sorgenti attive: LSP, path del filesystem, snippet (LuaSnip).
Preset keymap `default`: `<C-y>` accetta, `<C-e>` chiude, `<C-n>`/`<C-p>` naviga.
Firma della funzione abilitata (`signature.enabled = true`).

---

### Treesitter: parser aggiunti

Aggiunti i parser necessari al progetto, che mancavano nella configurazione
originale del fork:

```
php, html, css, javascript, python
```

Usato `branch = 'main'` di `nvim-treesitter`, che espone la nuova API
basata su `require('nvim-treesitter').install()` invece di `ensure_installed`.

---

### Debug: aggiunto DAP

Aggiunto stack per il debug interattivo Python:

- `nvim-dap` — client DAP: gestisce sessioni, breakpoint, stepping
- `nvim-dap-ui` — interfaccia grafica (variabili, stack, output, breakpoint)
- `nvim-dap-python` — configura `debugpy` come adapter

`debugpy` deve essere installato in un venv dedicato:
```sh
python3 -m venv ~/.venv/neovim-tools
~/.venv/neovim-tools/bin/pip install debugpy
```

Keymaps tutti sotto `<leader>d`:

| Keymap | Azione |
|---|---|
| `<leader>dc` | Avvia / continua |
| `<leader>do` | Step over |
| `<leader>di` | Step into |
| `<leader>dO` | Step out |
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Breakpoint condizionale |
| `<leader>dt` | Termina sessione |
| `<leader>du` | Toggle UI |

---

### Colorscheme: `tokyonight` → `gruvbox`

Sostituito il tema predefinito di kickstart (`tokyonight`) con
`ellisonleao/gruvbox.nvim`, variante dark a contrasto medio (`#282828`).

**Motivazione:** palette calda e neutra con leggibilità stabile su display
con calibrazioni diverse, senza la sensibilità alla temperatura colore del
pannello tipica di Solarized.

---

### Plugin aggiunto: `guess-indent.nvim`

Rileva automaticamente il tipo di indentazione del file aperto
(tab vs spazi, larghezza) senza configurazione manuale per ogni progetto.

---

### Diagnostiche: configurazione esplicita

Aggiunta configurazione esplicita di `vim.diagnostic.config` (non presente
di default in kickstart):

- diagnostiche non aggiornate durante la digitazione (`update_in_insert = false`)
- ordinate per gravità (errori prima dei warning)
- popup con bordo arrotondato
- sottolineatura da `WARN` in su
- apertura automatica del float con `[d` e `]d`

---

### Telescope: keymap aggiunto

Aggiunto `<leader>sc` → ricerca tra i comandi disponibili
(`builtin.commands`), non presente in kickstart.

---

### Plugin aggiunto: `telekasten.nvim`

Aggiunto `renerocksai/telekasten.nvim` per la gestione delle note con
approccio Zettelkasten. Sostituisce i due keymap manuali (`<leader>ni`,
`<leader>nn`) che erano definiti direttamente in `init.lua`.

Directory di lavoro: `~/notes/` (già usata dal workflow `dev`).
Sottodirectory create: `daily/`, `templates/`.

Keymaps sotto `<leader>n`:

| Keymap | Azione |
|---|---|
| `<leader>nf` | Trova nota (Telescope) |
| `<leader>nd` | Nota di oggi |
| `<leader>nn` | Nuova nota |
| `<leader>ng` | Grep nelle note |
| `<leader>nl` | Inserisci link |
| `<leader>nb` | Backlinks |

---

### Refactor: plugin custom spostati in `lua/custom/plugins/`

I plugin aggiunti al fork erano definiti direttamente in `init.lua`.
Spostati in file dedicati seguendo il pattern suggerito da Kickstart:

| File | Plugin |
|---|---|
| `colorscheme.lua` | `ellisonleao/gruvbox.nvim` |
| `lint.lua` | `mfussenegger/nvim-lint` |
| `debug.lua` | `nvim-dap` + `nvim-dap-ui` + `nvim-dap-python` |
| `claudecode.lua` | `coder/claudecode.nvim` |

`init.lua` ora contiene solo i plugin base di Kickstart.

**Fix:** aggiunto `{ import = 'custom.plugins' }` al `lazy.setup`. Senza
questa entry lazy.nvim non scansiona `lua/custom/plugins/` e i plugin
nei file separati non venivano caricati.

**Fix:** `telekasten.nvim` era finito in `lua/custom/plugins/init.lua`
invece che nel file dedicato `telekasten.lua`. Spostato per coerenza
con gli altri plugin custom.

---

### Diagnostiche: fix deprecazione `opts.jump.float`

Sostituito `jump = { float = true }` con `jump = { on_jump = vim.diagnostic.open_float }`
in `vim.diagnostic.config`. L'opzione `float` nel campo `jump` è deprecata
e verrà rimossa in Nvim 0.14.

**Nota:** `telekasten.nvim` emette un warning analogo per `vim.tbl_flatten`
(deprecata in Nvim 0.13) — il problema è nel sorgente del plugin, non nella
configurazione, e attende un aggiornamento upstream.

---

### Ambiente di riferimento

| Componente | Dettaglio |
|---|---|
| OS | Debian / KDE Desktop |
| Neovim | `/opt/nvim-linux-x86_64/bin` |
| Node.js | nvm → `~/.nvm/versions/node/v25.8.2/bin` |
| Python | pyenv → `~/.pyenv` |
| Progetto target | PHP/backend + HTML/CSS/JS/Python |
