local function copied_image(types)
  for _, mime in ipairs({ "text/uri-list", "text/plain" }) do
    if types:find(mime, 1, true) then
      local result = vim.system({ "wl-paste", "-n", "-t", mime }):wait()
      if result.code == 0 then
        for path in result.stdout:gmatch("[^\r\n]+") do
          if vim.startswith(path, "file:///") then
            path = vim.uri_to_fname(path)
          end
          if path:sub(1, 1) == "/" and vim.fn.filereadable(path) == 1 then
            local kind = vim.system({ "file", "-Lb", "--mime-type", "--", path }):wait()
            if kind.stdout:match("^image/") then
              return path
            end
          end
        end
      end
    end
  end
end

local path

local function paste()
  if
    (vim.v.register ~= '"' and vim.v.register ~= "+")
    or vim.v.count > 0
    or not vim.o.clipboard:find("unnamedplus")
    or vim.fn.executable("wl-paste") == 0
  then
    return "p"
  end
  local types = vim.system({ "wl-paste", "--list-types" }):wait(500).stdout or ""
  local png = types:find("image/png", 1, true)
  if not png and not types:find("text/uri-list", 1, true) then
    return "p"
  end
  path = copied_image(types)
  return (path or png) and "<Plug>(PasteImagePath)" or "p"
end

local function paste_image_path()
  if not path then
    local clipboard = require("img-clip.clipboard")
    local dir = assert(vim.uv.fs_mkdtemp("/tmp/nvim-image-XXXXXX"))
    path = dir .. "/image.png"
    if not clipboard.save_image(path) or vim.fn.getfsize(path) <= 0 then
      vim.fn.delete(dir, "rf")
      return vim.notify("Could not save clipboard image", vim.log.levels.ERROR)
    end
  end
  vim.api.nvim_put({ path }, "c", true, true)
end

return {
  "HakonHarnes/img-clip.nvim",
  opts = { default = { drag_and_drop = { enabled = false } } },
  keys = {
    { "p", paste, expr = true, desc = "Paste text or image path" },
    { "<Plug>(PasteImagePath)", paste_image_path, desc = "Paste image path" },
  },
}
