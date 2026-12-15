return {
  {
    "saghen/blink.cmp",
    dependencies = { "saghen/blink.compat" },
    opts = {
      sources = {
        compat = { "cmp_r" },
        providers = {
          cmp_r = { kind = "R" },
        },
      },
    },
  },
}
