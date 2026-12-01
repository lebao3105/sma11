local buildaux = os.projectdir() .. "/build-aux/"

add_moduledirs(buildaux .. "utils")
add_repositories("3rd 3rdparty", { rootdir = buildaux })
add_imports("miscs", "targets")
add_requires("gettext", { optional = true })
includes(buildaux .. "options.lua", "options.lua")

for _, p in ipairs(os.files("src/*")) do
    if path.extension(p) ~= ".pp" then
        goto continue
    end

    local name = path.basename(p)
    if (name == "small.registry") and
       not (is_plat("windows") or is_plat("msys")) then
        goto continue
    end

    if name == "small.i18n" then
        goto continue
    end

    target(name)
        add_files(p)
        set_toolchains("fpc")

        on_load(function (target)
            targets.on_target_load(target)
            target:add("defines", "NO_PROG")
            if (is_plat("windows") or is_plat("msys")) and
               not get_config("use-win-console") then
                target:add("defines", "USE_VT_SEQ")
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

includes(buildaux .. "tasks/docs", buildaux .. "tasks/i18n")
