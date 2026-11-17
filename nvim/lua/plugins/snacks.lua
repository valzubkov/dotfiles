local function remote_default_branch(root)
  for _, ref in ipairs({ "origin/HEAD", "origin/main", "origin/master" }) do
    local result = vim.system(
      { "git", "rev-parse", "--verify", "--quiet", ref },
      { cwd = root, text = true }
    ):wait()

    if result.code == 0 then
      return ref
    end
  end
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>gD",
        function()
          local root = Snacks.git.get_root()
          local base = root and remote_default_branch(root)

          if not base then
            Snacks.notify.error("Could not find origin's default branch")
            return
          end

          Snacks.picker.git_diff({ base = base, group = true, cwd = root })
        end,
        desc = "Git Diff (origin)",
      },
    },
  },
}
