-- lua/plugins/schemastore.lua
-- JSON/YAML schema catalog. Consumed by the jsonls config in lua/lsp/init.lua
-- (require("schemastore").json.schemas{...}), which pulls it in — hence lazy=true.
return { "b0o/schemastore.nvim", lazy = true }
