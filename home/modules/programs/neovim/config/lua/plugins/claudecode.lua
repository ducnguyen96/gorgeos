-- Toggle Claude under a given account. `dir = nil` means the default ~/.claude:
-- CLAUDE_CONFIG_DIR must then be unset, as setting it to ~/.claude makes the CLI
-- look for .claude.json inside that folder instead of $HOME.
local function toggle(dir)
  return function()
    dir = dir and vim.fn.expand(dir)
    if vim.env.CLAUDE_CONFIG_DIR == dir then
      vim.cmd("ClaudeCode")
      return
    end

    -- Switching ends the running session. Stop before changing lock_dir so the
    -- old lock file is removed from the right place.
    vim.cmd("ClaudeCodeClose")
    vim.cmd("ClaudeCodeStop")
    vim.env.CLAUDE_CONFIG_DIR = dir
    -- The plugin resolves this only once, when it is first loaded.
    require("claudecode.lockfile").lock_dir = (dir or vim.fn.expand("~/.claude")) .. "/ide"
    vim.cmd("ClaudeCodeStart")
    vim.cmd("ClaudeCode")
  end
end

return {
  "coder/claudecode.nvim",
  keys = {
    { "<leader>ac", toggle(nil), desc = "Toggle Claude" },
    { "<leader>aj", toggle("~/.claude-jose"), desc = "Toggle Claude (jose)" },
  },
}
