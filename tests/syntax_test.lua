for _,file in ipairs({"Core.lua","Providers.lua","Settings.lua","Bags.lua","tests/core_test.lua","tests/providers_test.lua","tests/bags_test.lua"}) do
    assert(loadfile(file))
end
print("syntax passed")
