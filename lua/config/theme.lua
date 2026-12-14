-- Modo claro/oscuro: sigue a macOS, salvo que lo cambies a mano con <leader>ut.
local M = {}

local READ_STYLE = { "defaults", "read", "-g", "AppleInterfaceStyle" }
local follow_system = true

local function mode_from(out) return (out.stdout or ""):match("Dark") and "dark" or "light" end

local function read_system_sync()
  if vim.fn.has("mac") == 0 then
    return "dark"
  end
  return mode_from(vim.system(READ_STYLE, { text = true }):wait())
end

function M.set(mode)
  if vim.o.background ~= mode then
    vim.o.background = mode
  end
end

function M.toggle()
  follow_system = false
  M.set(vim.o.background == "dark" and "light" or "dark")
  vim.notify("Tema: " .. vim.o.background .. " (manual)", vim.log.levels.INFO)
end

function M.auto()
  follow_system = true
  M.set(read_system_sync())
  vim.notify("Tema: sigue a macOS (" .. vim.o.background .. ")", vim.log.levels.INFO)
end

local function sync_with_system()
  if not follow_system then
    return
  end
  vim.system(READ_STYLE, { text = true }, function(out)
    vim.schedule(function()
      if follow_system then
        M.set(mode_from(out))
      end
    end)
  end)
end

function M.setup()
  -- Fijarlo antes de cargar plugins evita el parpadeo y que el terminal lo sobrescriba.
  vim.o.background = read_system_sync()
  if vim.fn.has("mac") == 1 then
    vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
      group = vim.api.nvim_create_augroup("user_theme", { clear = true }),
      callback = sync_with_system,
    })
  end
  vim.api.nvim_create_user_command("ThemeToggle", M.toggle, { desc = "Alternar claro/oscuro" })
  vim.api.nvim_create_user_command("ThemeAuto", M.auto, { desc = "Seguir el modo de macOS" })
end

return M
