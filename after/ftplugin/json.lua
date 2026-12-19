local function package_info(method)
  return function()
    require("package-info")[method]()
  end
end

if vim.fn.expand "%:t" == "package.json" then
  map("n", "<leader>ns", package_info "show", { buf = 0 })
  map("n", "<leader>nc", package_info "hide", { buf = 0 })
  map("n", "<leader>nu", package_info "update", { buf = 0 })
  map("n", "<leader>nd", package_info "delete", { buf = 0 })
  map("n", "<leader>ni", package_info "install", { buf = 0 })
  map("n", "<leader>nr", package_info "reinstall", { buf = 0 })
  map("n", "<leader>np", package_info "change_version", { buf = 0 })
end
