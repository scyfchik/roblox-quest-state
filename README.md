# Quest State

Daily and weekly UTC quest rollover, progress tracking and claim state.

## Usage

Place the ModuleScript on the server. Pass a server-owned profile's quest table and trusted definitions.

```lua
local Quest = require(script.Parent.QuestState)
local entries = {}
local definition = {Id = "collect", Category = "Daily", Event = "Collected", Goal = 3}
Quest.Record(entries, {definition}, "Collected", 3, os.time())
local ok = Quest.TryClaim(entries, definition, os.time())
```

## Scope

State module only. Reward delivery and persistence must be committed with the claim flag in the same server-owned transaction. Do not expose Record or TryClaim directly to clients.

## Studio checks

Check a daily UTC rollover, Monday rollover, duplicate claim, invalid increment and progress cap.

## Source

Adapted from The Last Shift: `src/shared/Util/QuestState.lua`, `src/server/Services/QuestService.lua`. Standalone extraction/refactoring and examples prepared with AI assistance. Review before publishing; no license assigned. Studio runtime validation is pending.
