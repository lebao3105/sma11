local buildaux = os.projectdir() .. "/../pascal-xmake-aux/"

add_moduledirs(buildaux .. "utils")
add_repositories("3rd " .. buildaux .. "3rdparty")
add_imports("miscs", "targets")
add_requires("gettext", { optional = true })
includes(buildaux .. "options.lua", "options.lua")

for _, p in ipairs(os.files("src/*")) do
    if path.extension(p) ~= ".pp" then
        goto continue
    end

    local name = path.basename(p)

    if name:endswith("i18n") then
        goto continue
    end

    target(name)
        add_files(p)
        set_toolchains("fpc")

        on_config(function (target)
            targets.on_target_config(target)
            target:add("pcflags", "@cc.cfg")
            target:add("defines", "NO_PROG")
            if is_plat("windows") then
                target:add("pcflags", "-WC") -- Same as {$apptype console}?
                if not get_config("use-win-console") then
                    target:add("defines", "USE_VT_SEQ")
                end
            end
        end)

        before_build(function (target)
            targets.before_target_build(target, os.projectdir() .. "/i18n/%s/", name .. ".mo")
        end)

        before_install(function(target)
            raise("xmake install for this target is not implemented!")
        end)
    ::continue::
end

includes(buildaux .. "tasks/docs.lua", buildaux .. "tasks/i18n.lua")
