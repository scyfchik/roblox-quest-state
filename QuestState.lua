local State = {}
function State.Period(category, now)
    if category == "Daily" then return math.floor(now / 86400), (math.floor(now / 86400) + 1) * 86400 end
    -- Weeks start on Monday at 00:00 UTC.
    if category == "Weekly" then
        local week = math.floor((now + 3 * 86400) / 604800)
        return week, (week + 1) * 604800 - 3 * 86400
    end
    return 0, 0
end
function State.Normalize(raw)
    local result = {}
    if type(raw) ~= "table" then return result end
    for id, entry in pairs(raw) do
        if type(id) == "string" and #id <= 100 and type(entry) == "table" then
            local progress, period = tonumber(entry.Progress), tonumber(entry.Period)
            if progress and period and progress == progress and period == period
                and progress >= 0 and progress < 1e12 and period >= 0 and period < 1e9 then
                result[id] = { Progress=math.floor(progress), Period=math.floor(period), Claimed=entry.Claimed==true }
            end
        end
    end
    return result
end
function State.Get(entries, definition, now)
    local period, resets = State.Period(definition.Category, now)
    local entry = entries[definition.Id]
    if not entry or entry.Period ~= period then
        entry = { Period=period, Progress=0, Claimed=false }
        entries[definition.Id] = entry
    end
    return entry, resets
end
function State.Record(entries, definitions, event, amount, now)
    if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount == math.huge or amount % 1 ~= 0 then return false end
    local changed = false
    for _, quest in ipairs(definitions) do
        if quest.Event == event then
            local entry = State.Get(entries, quest, now)
            if not entry.Claimed and entry.Progress < quest.Goal then
                entry.Progress = math.min(quest.Goal, entry.Progress + amount)
                changed = true
            end
        end
    end
    return changed
end

-- The caller must commit the claimed flag and reward in the same profile transaction.
function State.TryClaim(entries, definition, now)
    local entry = State.Get(entries, definition, now)
    if entry.Claimed then return false, "AlreadyClaimed" end
    if entry.Progress < definition.Goal then return false, "NotReady" end
    entry.Claimed = true
    return true
end
return State
