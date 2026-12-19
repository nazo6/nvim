local function crates(method)
  return function()
    require("crates")[method]()
  end
end

if vim.fn.expand "%:t" == "Cargo.toml" then
  map("n", "ct", crates "toggle", { buf = 0 })
  map("n", "cr", crates "reload", { buf = 0 })

  map("n", "cv", crates "show_versions_popup", { buf = 0 })
  map("n", "cf", crates "show_features_popup", { buf = 0 })

  map("n", "cu", crates "update_crates", { buf = 0 })
  map("n", "ca", crates "update_all_crates", { buf = 0 })
  map("n", "cU", crates "upgrade_crates", { buf = 0 })
  map("n", "cA", crates "upgrade_all_crates", { buf = 0 })
end
