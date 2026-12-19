return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    -- Prefer the project's Prettier when it already understands Astro.
    opts.formatters_by_ft.astro = { "prettier", "prettier_astro", stop_after_first = true }
    opts.formatters.prettier_astro = {
      inherit = "prettier",
      command = "prettier-astro",
    }
  end,
}
