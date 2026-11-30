-- Tab commands run in the project shell, with its normal PATH.
local agents = {
  name = "agents",
  command = require("kriscard.agent").tab_command,
}
local editor = { name = "editor", command = "nvim +GoToFile" }
local terminal = { name = "terminal" }
local development = { editor, { name = "lazygit", command = "lazygit" }, agents }
local shells = { terminal, { name = "scratch" }, agents }

return {
  { group = "Dotfiles", name = "dotfiles ⚙️", cwd = "~/.dotfiles", tabs = development },
  { group = "Dotfiles", name = "Ghostty config 👻", cwd = "~/.config/ghostty/", tabs = { { name = "editor", command = "nvim config" }, terminal, agents } },

  { group = "Personal", name = "Chris blog ✍️", cwd = "~/projects/christophercardoso.dev/", tabs = development },
  { group = "Personal", name = "Home 🏠", cwd = "~/", tabs = shells },
  { group = "Personal", name = "Job Radar 👨‍💻", cwd = "~/projects/job-radar/", tabs = development },
  { group = "Personal", name = "Kriscard-Context 👨‍💻", cwd = "~/projects/Kriscard-Context/", tabs = development },
  { group = "Personal", name = "Kriscard-Stack 👨‍💻", cwd = "~/projects/Kriscard-Stack/", tabs = development },
  { group = "Personal", name = "Learning 📚", cwd = "~/learning/", tabs = shells },
  { group = "Personal", name = "Markly 👨‍💻", cwd = "~/projects/markly/", tabs = development },
  { group = "Personal", name = "Obsidian Web Clippers 📎", cwd = "~/projects/obsidian-web-clippers/", tabs = development },
  { group = "Personal", name = "Obsidian 🧠", cwd = "~/obsidian-vault-kriscard/", tabs = development },
  { group = "Personal", name = "Playground 🧪", cwd = "~/projects/playground/", tabs = { editor, terminal, agents } },
  { group = "Personal", name = "Projects 📂", cwd = "~/projects/", tabs = shells },
  { group = "Personal", name = "Skills 🤖", cwd = "~/projects/Skills/", tabs = development },

  { group = "Work", name = "Roofr dev 👨‍💻", cwd = "~/Code/roofr-dev/roofr/", tabs = { editor, { name = "roofr-dev", command = "yarn dev" }, agents } },
  { group = "Work", name = "Skills work 🤖", cwd = "~/Code/Skills/", tabs = development },
}
