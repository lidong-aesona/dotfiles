# Share portable preferences, deny rules, plugins and every shared hook; preserve machine-local policy.
# Drop the machine's own window first: without a shared one, Claude Code uses its automatic window.
del(.autoCompactWindow) as $local
| $shared[0] as $shared
| ($shared | {
    statusLine,
    attribution,
    voice,
    voiceEnabled,
    skipDangerousModePermissionPrompt,
    theme,
    agentPushNotifEnabled,
    autoCompactWindow,
    cleanupPeriodDays,
    modelSettings
  } | with_entries(select(.value != null))) as $portable
| $local + $portable
| reduce ("enabledPlugins", "extraKnownMarketplaces") as $key (.;
    if $shared[$key] then .[$key] += $shared[$key] else . end)
| reduce ($shared.permissions.deny // [])[] as $rule (.;
    if (.permissions.deny // []) | index($rule) then . else .permissions.deny += [$rule] end)
| reduce (($shared.hooks // {}) | to_entries[]) as $event (.;
    .hooks[$event.key] = (
      reduce $event.value[] as $hook
        (.hooks[$event.key] // [];
         if index($hook) == null then . + [$hook] else . end)
    ))
