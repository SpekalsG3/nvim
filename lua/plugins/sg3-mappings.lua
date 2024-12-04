return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        i = {
          ["<C-K>"] = { "<Up>", noremap = true },
          ["<C-J>"] = { "<Down>", noremap = true },
          ["<C-H>"] = { "<Left>", noremap = true },
          ["<C-L>"] = { "<Right>", noremap = true },
        },
      },
    },
  },
}
