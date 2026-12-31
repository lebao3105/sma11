-- Available platforms can be seen at XMake dir/platforms
-- Each folder is a platform (except `cross`)
if is_plat("iphoneos", "watchos") then
    cprint("${blue}note: you'll have to have something like " ..
           "jailbroken iOS to use this product.${clear}")
elseif is_plat("haiku", "bsd", "harmony") then
    cprint("${color.warning}there is very limited support for the current " ..
           "build platform due to different API set and/or lack of testers.")
end

-- should I add mingw and msys? They use VT sequence-compatible terminal
if is_plat("windows") then
    option("use-win-console")
        set_showmenu(true)
        set_description(
            "Use Windows Console API instead of escape sequences." ..
            "This removes compatibility with older Windows Consoles."
        )
        set_default(false)
end

option("use-fpctest")
    set_showmenu(true)
    set_description("Use FPCTest (which comes with FPC) as the test framework")
    set_default(true)
