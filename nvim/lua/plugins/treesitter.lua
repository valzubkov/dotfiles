return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      -- The main-branch rewrite prepends this directory to runtimepath only
      -- when install_dir is explicitly provided.
      install_dir = vim.fn.stdpath("data") .. "/site",
    },
  },
}
