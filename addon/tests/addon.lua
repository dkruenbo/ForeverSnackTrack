local addonPath = (arg[0]:match("^(.*[/\\])") or "") .. "../"

local function setup(settings, accountSettings, legacySettings)
	local state = {
		now = 100,
		level = 59,
		flying = false,
		chats = 0,
		messages = {},
		food = "Increases experience from kills by 5%",
		classID = 0,
		subclassID = 5,
		items = { { bagID = 0, slot = 1, itemID = 1, stackCount = 1 } },
		itemTypes = {},
		itemNames = {},
		foodsByItem = {},
		statLinesByItem = {},
		usedItems = {},
		menuEntries = {},
		dropdownAnchor = nil,
		pendingTimers = {},
		tickers = {},
		expiryTimer = nil,
		bagReads = 0,
		buffReads = 0,
		auraReads = 0,
		auraExpirationTime = nil,
		foodTooltips = {},
		buffTooltips = {},
		spellDescriptions = {},
		auras = nil,
		traitReads = 0,
		position = { x = 10, y = 20, mapID = 1 },
		speed = 0,
		speedIsSecret = false,
	}
	local methods = {}
	local function object()
		return setmetatable({ scripts = {}, shown = false }, { __index = function(_, key)
			return methods[key] or function() end
		end })
	end
	function methods:SetScript(event, callback) self.scripts[event] = callback end
	function methods:GetScript(event) return self.scripts[event] end
	function methods:SetSize(width, height) self.size = { width, height } end
	function methods:CreateFontString() return object() end
	function methods:CreateTexture()
		local texture = object()
		local textures = rawget(self, "textures")
		if not textures then
			textures = {}
			rawset(self, "textures", textures)
		end
		table.insert(textures, texture)
		return texture
	end
	function methods:SetTexture(texture) self.texture = texture end
	function methods:SetTexCoord(...) self.texCoord = { ... } end
	function methods:SetVertexColor(...) self.vertexColor = { ... } end
	function methods:SetAlpha(alpha) self.alpha = alpha end
	function methods:SetText(text) self.textValue = text end
	function methods:GetText() return rawget(self, "textValue") or "" end
	function methods:GetStringHeight()
		return math.max(20, math.ceil(#self:GetText() / 40) * 20)
	end
	function methods:GetWidth()
		return self.size and self.size.width or 0
	end
	function methods:SetChecked(value) self.checked = value end
	function methods:GetChecked() return self.checked end
	function methods:SetValue(value)
		if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
	end
	function methods:Show() self.shown = true end
	function methods:Hide() self.shown = false end
	function methods:IsShown() return self.shown end
	function methods:SetShown(shown) self.shown = not not shown end
	function methods:SetScale(scale) self.scale = scale end
	function methods:SetFrameStrata(strata) self.strata = strata end
	function methods:SetFrameLevel(level) self.frameLevel = level end
	function methods:GetFrameLevel() return rawget(self, "frameLevel") or 0 end
	function methods:GetEffectiveScale() return rawget(self, "scale") or 1 end
	function methods:GetCenter() return rawget(self, "centerX") or 0, rawget(self, "centerY") or 0 end
	function methods:GetID() return rawget(self, "id") end
	function methods:GetParent() return rawget(self, "parent") end
	function methods:SetPoint(...) self.point = { ... } end
	function methods:EnableMouse(enabled) self.mouseEnabled = enabled end
	function methods:RegisterForClicks(...) self.registeredClicks = { ... } end
	function methods:SetAttribute(key, value)
		local attributes = rawget(self, "attributes") or {}
		rawset(self, "attributes", attributes)
		attributes[key] = value
	end
	function methods:GetAttribute(key)
		local attributes = rawget(self, "attributes")
		return attributes and attributes[key]
	end
	function CreateFrame(_, name, parent, template)
		local frame = object()
		frame.template = template
		if name then
			_G[name .. "Text"] = object()
		elseif not parent and not state.eventFrame then
			state.eventFrame = frame
		end
		return frame
	end
	UIParent = object()
	GameTooltip = { lines = {}, shown = false }
	function GameTooltip:SetOwner(owner) self.owner = owner end
	function GameTooltip:IsOwned(owner) return self.owner == owner end
	function GameTooltip:SetText(text) self.lines = { text } end
	function GameTooltip:AddLine(text) table.insert(self.lines, text) end
	function GameTooltip:Show() self.shown = true end
	function GameTooltip:Hide() self.shown = false end
	SlashCmdList = {}
	C_Timer = { After = function(delay, callback)
		if delay == 0.5 then
			table.insert(state.pendingTimers, callback)
		else
			state.expiryTimer = { delay = delay, callback = callback }
		end
	end, NewTicker = function(interval, callback)
		local ticker = { interval = interval, callback = callback }
		table.insert(state.tickers, ticker)
		return ticker
	end }
	if settings and settings.missingDropdownApis then
		UIDropDownMenu_SetSelectedValue, UIDropDownMenu_SetWidth = nil, nil
		UIDropDownMenu_Initialize, UIDropDownMenu_CreateInfo, UIDropDownMenu_AddButton = nil, nil, nil
	else
		UIDropDownMenu_SetSelectedValue = function() end
		UIDropDownMenu_SetWidth = function() end
		UIDropDownMenu_Initialize = function(dropdown, initialize) dropdown.initialize = initialize end
		UIDropDownMenu_CreateInfo = function() return {} end
		UIDropDownMenu_AddButton = function(info) table.insert(state.menuEntries, info) end
	end
	ToggleDropDownMenu = function(_, _, dropdown, anchorName)
		state.dropdownAnchor = anchorName
		state.menuEntries = {}
		dropdown.initialize(dropdown, 1)
	end
	Settings, InterfaceOptions_AddCategory = nil, nil
	function GetTime() return state.now end
	function UnitLevel(unit)
		assert(unit == "player")
		return state.level
	end
	function GetLocale() return settings and settings.locale or "enUS" end
	function IsResting() return state.resting end
	function IsFlying() return state.flying end
	C_QuestLog = { IsOnQuest = function(questID) return questID == 619 and state.onWingQuest or false end }
	function UnitOnTaxi(unit)
		assert(unit == "player")
		return state.onTaxi or false
	end
	function GetUnitSpeed(unit)
		assert(unit == "player")
		return state.speed
	end
	function issecretvalue(value)
		return state.speedIsSecret and value == state.speed
	end
	function UnitPosition(unit)
		assert(unit == "player")
		local position = state.position
		return position.x, position.y, 0, position.mapID
	end
	function UnitAffectingCombat() return state.combat end
	function UnitIsDeadOrGhost(unit)
		assert(unit == "player")
		return state.dead
	end
	function IsIndoors() return state.indoors end
	function UnitIsSitting(unit)
		assert(unit == "player")
		return state.sitting
	end
	function GetItemInfo(itemID) return state.itemNames[itemID] end
	STAT_STRENGTH, STAT_AGILITY, STAT_INTELLECT = "Strength", "Agility", "Intellect"
	STAT_STAMINA, STAT_SPIRIT = "Stamina", "Spirit"
	NUM_BAG_SLOTS = 0
	RETRIEVING_ITEM_INFO = "Retrieving item information"
	ITEM_SPELL_TRIGGER_ONUSE = "Use:"
	C_Spell = { GetSpellDescription = function(spellID) return state.spellDescriptions[spellID] end }
	C_Traits, C_ClassTalents, Enum = nil, nil, nil
	if settings and settings.mockTraits then
		state.gourmandRank = settings.mockGourmandRank or 0
		Enum = { TraitConfigType = { Legacy = 5 } }
		C_Traits = {
			GetConfigsByType = function() return { 101 } end,
			GetConfigInfo = function() return { treeIDs = { 201 } } end,
			GetTreeNodes = function() return { 301 } end,
			GetNodeInfo = function()
				state.traitReads = state.traitReads + 1
				return { entryIDs = { 401 }, ranksPurchased = state.gourmandRank }
			end,
			GetEntryInfo = function() return { definitionID = 501 } end,
			GetDefinitionInfo = function() return { spellID = 1225499 } end,
		}
	end
	C_Item = { GetItemInfoInstant = function(itemID)
		local itemType = state.itemTypes[itemID]
		return itemID, nil, nil, nil, nil,
			itemType and itemType[1] or state.classID,
			itemType and itemType[2] or state.subclassID
	end }
	C_Container = {
		GetContainerNumSlots = function(bagID)
			if state.empty then return 0 end
			local slotCount = 0
			for _, item in ipairs(state.items) do
				if item.bagID == bagID then slotCount = math.max(slotCount, item.slot) end
			end
			return slotCount
		end,
		GetContainerItemInfo = function(bagID, slot)
			for _, item in ipairs(state.items) do
				if item.bagID == bagID and item.slot == slot then
					return {
						itemID = item.itemID,
						itemName = state.itemNames[item.itemID],
						stackCount = item.stackCount,
					}
				end
			end
		end,
		UseContainerItem = function(bagID, slot)
			for _, item in ipairs(state.items) do
				if item.bagID == bagID and item.slot == slot then
					table.insert(state.usedItems, { bagID = bagID, slot = slot, itemID = item.itemID })
					return
				end
			end
		end,
	}
	C_TooltipInfo = {
		GetBagItem = function(bagID, slot)
			state.bagReads = state.bagReads + 1
			if state.partial then return { lines = { { leftText = "Food" } } } end
			local itemID = 1
			for _, item in ipairs(state.items) do
				if item.bagID == bagID and item.slot == slot then itemID = item.itemID end
			end
			if state.foodTooltips[itemID] then return state.foodTooltips[itemID] end
			local lines = { { leftText = "Food" }, { leftText = state.foodsByItem[itemID] or state.food } }
			for _, text in ipairs(state.statLinesByItem[itemID] or {}) do
				table.insert(lines, { leftText = text })
			end
			return { lines = lines }
		end,
		GetUnitBuff = function(_, index)
			state.buffReads = state.buffReads + 1
			local aura = state.auras and state.auras[index]
			return state.buffTooltips[index] or { lines = { { leftText = aura and aura.name or state.buff } } }
		end,
	}
	C_UnitAuras = {
		GetAuraDataByIndex = function(_, index)
			state.auraReads = state.auraReads + 1
			if state.blockAuraIndex then error("aura index access is blocked") end
			if state.auras then return state.auras[index] end
			if index == 1 and state.buff then
				return { spellId = 1, name = "Well Fed", expirationTime = state.auraExpirationTime }
			end
		end,
		GetPlayerAuraBySpellID = function(spellID)
			state.playerAuraReads = (state.playerAuraReads or 0) + 1
			for _, aura in ipairs(state.auras or {}) do
				if aura.spellId == spellID then
					return aura
				end
			end
		end,
	}
	C_Secrets = { ShouldUnitAuraIndexBeSecret = function()
		return state.blockAuraIndex or false
	end }
	DEFAULT_CHAT_FRAME = { AddMessage = function(_, message)
		state.chats = state.chats + 1
		table.insert(state.messages, message)
	end }
	ForeverSnackTrackCharDB = settings
	ForeverSnackTrackDB, ForeverExpFoodDB = accountSettings, legacySettings
	local ns = {}
	assert(loadfile(addonPath .. "Locale.lua"))()
	for _, path in ipairs({ "Core.lua", "Food.lua", "ScreenAlert.lua", "SleepingBag.lua", "Options.lua" }) do
		assert(loadfile(addonPath .. path))("ForeverSnackTrack", ns)
	end
	function state:event(event, ...)
		self.eventFrame.scripts.OnEvent(self.eventFrame, event, ...)
	end
	function state:runTimers()
		local pendingTimers = self.pendingTimers
		self.pendingTimers = {}
		for _, callback in ipairs(pendingTimers) do callback() end
	end
	function state:runTicker(interval)
		for _, ticker in ipairs(self.tickers) do
			if ticker.interval == interval then
				ticker.callback()
			end
		end
	end
	function state:runExpiryTimer()
		local timer = self.expiryTimer
		assert(timer)
		self.expiryTimer = nil
		self.now = self.now + timer.delay
		timer.callback()
	end
	state:event("ADDON_LOADED", "ForeverSnackTrack")
	return ns, state
end

do
	local ns, state = setup({ trackSleepingBagBuff = false, screenAlerts = false })
	state.items = {}
	NUM_BAG_SLOTS = 4
	C_Container.GetContainerNumSlots = function() return 20 end
	local scans, slots, cooldownReads = 0, 0, 0
	local scan, itemInfo = ns.Scan, C_Container.GetContainerItemInfo
	ns.Scan = function() scans = scans + 1; return scan() end
	C_Container.GetContainerItemInfo = function(...)
		slots = slots + 1
		return itemInfo(...)
	end
	local ready = false
	C_Container.GetContainerItemCooldown = function(bagID, slot)
		local item = state.items[1]
		if not item then return end
		assert(bagID == item.bagID and slot == item.slot)
		cooldownReads = cooldownReads + 1
		return state.now, ready and 0 or 3600, 1
	end
	local function burst(expectedTimers, expectedScans, expectedReads)
		local beforeScans, beforeSlots, beforeReads = scans, slots, cooldownReads
		for eventIndex = 1, 20 do state:event("BAG_UPDATE_COOLDOWN") end
		assert(#state.pendingTimers == expectedTimers)
		state:runTimers()
		assert(scans - beforeScans == expectedScans and slots == beforeSlots)
		assert(cooldownReads - beforeReads == expectedReads)
	end
	state:event("PLAYER_LOGIN")
	burst(0, 0, 0)
	ns.db.trackSleepingBagBuff = true
	ns.Scan()
	burst(1, 0, 0)
	state.items[1] = { bagID = 4, slot = 20, itemID = 211527, stackCount = 1 }
	state.itemTypes[211527] = { 15, 0 }
	state:event("BAG_UPDATE_DELAYED")
	burst(1, 0, 1)
	state.items[1].bagID, state.items[1].slot = 1, 3
	state:event("BAG_UPDATE_DELAYED")
	local chats = state.chats
	ready = true
	state:event("BAG_UPDATE_COOLDOWN")
	state.combat = true
	local beforeScans, beforeSlots, beforeReads = scans, slots, cooldownReads
	state:runTimers()
	assert(scans == beforeScans and slots == beforeSlots and cooldownReads == beforeReads)
	burst(0, 0, 0)
	state.combat, state.level = false, 60
	burst(0, 0, 0)
	state.level = 59
	burst(1, 1, 2)
	assert(state.chats == chats + 1 and ns.GetSleepingBagStatus().cooldownReady)
	burst(1, 0, 1)
	state.items = {}
	state:event("BAG_UPDATE_DELAYED")
	assert(not ns.GetSleepingBagStatus().bagPresent)
	burst(1, 0, 0)
end

do
	local ns, state = setup({ screenAlerts = false })
	NUM_BAG_SLOTS = 4
	C_Container.GetContainerNumSlots = function() return 20 end
	state:event("PLAYER_LOGIN")
	local slots, speedReads, hideCalls = 0, 0, 0
	local itemInfo, hide = C_Container.GetContainerItemInfo, ns.HideScreenAlert
	C_Container.GetContainerItemInfo = function(...)
		slots = slots + 1
		return itemInfo(...)
	end
	GetUnitSpeed = function() speedReads = speedReads + 1; return 0 end
	ns.HideScreenAlert = function(...) hideCalls = hideCalls + 1; return hide(...) end
	local auraReads = state.auraReads
	for index = 1, 20 do state:event("GET_ITEM_INFO_RECEIVED", 9000 + index) end
	assert(#state.pendingTimers == 0 and slots == 0 and state.auraReads == auraReads)
	for index = 1, 20 do state:event("GET_ITEM_INFO_RECEIVED", 1) end
	assert(#state.pendingTimers == 1 and slots == 0)
	state:runTimers()
	assert(slots == 100 and state.auraReads == auraReads)
	state:event("BAG_UPDATE_DELAYED")
	assert(slots == 200 and state.auraReads == auraReads)
	state:event("UNIT_AURA", "player")
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads > auraReads)
	state:runTimers()
	for _, tracking in ipairs({ false, true }) do
		ns.db.trackSleepingBagBuff = tracking
		state.flying = false
		state:runTicker(0.25)
		local beforeSlots, beforeAuras, beforeHides = slots, state.auraReads, hideCalls
		for tick = 1, 240 do state:runTicker(0.25) end
		state.flying = true
		for tick = 1, 240 do state:runTicker(0.25) end
		assert(speedReads == 0 and hideCalls == beforeHides and slots == beforeSlots and state.auraReads == beforeAuras)
	end
end

do
	local ns, state = setup({ trackSleepingBagBuff = true })
	state.level = 60
	ns.Scan()
	state.level, state.combat = 59, true
	ns.Scan()
	assert(not state.playerAuraReads and state.bagReads == 0)
	state.combat, state.resting = false, true
	ns.ToggleSleepingBagTimeline()
	local timeline = assert(ns.sleepingBagTimeline)
	local labels, bars = 0, 0
	timeline.label.SetText = function() labels = labels + 1 end
	timeline.progress.SetValue = function() bars = bars + 1 end
	for tick = 1, 16 do
		state.now = state.now + 0.0625
		timeline.scripts.OnUpdate(timeline, 0.0625)
	end
	assert(bars == 4 and labels == 1)
end

do
	local ns, state = setup()
	local original = state.items[1]
	state.foodTooltips[1] = { lines = { { leftText = "Bread" }, { leftText = "Use: Restores health" } } }
	ns.Scan()
	assert(#ns.GetAvailableFoods() == 0)
	state.items = {}
	state:event("BAG_UPDATE_DELAYED")
	state.foodTooltips[1] = nil
	state:event("GET_ITEM_INFO_RECEIVED", 1, true)
	assert(#state.pendingTimers == 0)
	state.items = { original }
	state:event("BAG_UPDATE_DELAYED")
	local food = assert(ns.GetAvailableFoods()[1])
	state.statLinesByItem[1], state.statLinesByItem[2] = { "+6 Strength" }, { "+9 Agility" }
	original.itemID = 2
	local reads = state.bagReads
	assert(ns.GetFoodStats(food) == nil and state.bagReads == reads)
	original.itemID = 1
	assert(ns.GetFoodStats(food)[1] == "+6 Str")
end

do
	local ns, state = setup({ buffExpiryWarningMinutes = 0 })
	state.items[1].stackCount = 3
	state.buff, state.auraExpirationTime = "Increases experience from kills by 3%", state.now + 30
	ns.Scan()
	assert(ns.alertFrame:IsShown())
	local reads = state.auraReads
	state.items[1].stackCount = 4
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads == reads and ns.alertFrame:IsShown())
	state.items[1].stackCount = 3
	state.buff = "Increases experience from kills by 5%"
	state:event("UNIT_AURA", "player")
	state:event("BAG_UPDATE_DELAYED")
	assert(#state.pendingTimers == 1 and state.auraReads > reads and not ns.alertFrame:IsShown())
	state:runTimers()
	reads = state.auraReads
	state.items[2] = { bagID = 0, slot = 2, itemID = 2, stackCount = 1 }
	state.foodsByItem[2] = "Increases experience from kills by 10%"
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads > reads and ns.alertFrame:IsShown())
end

do
	local ns, state = setup({ buffExpiryWarningMinutes = 0 })
	state.buff, state.auraExpirationTime = state.food, state.now + 3
	ns.Scan()
	local reads = state.auraReads
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads == reads and state.chats == 0)
	state.now, state.buff = state.auraExpirationTime, nil
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads > reads and state.chats == 1 and ns.alertFrame:IsShown())
end

do
	local ns, state = setup({ buffExpiryWarningMinutes = 0 })
	state.auras = {
		{ spellId = 1, name = "Well Fed", expirationTime = state.now + 30 },
		{ spellId = 2, name = "Loading" },
	}
	state.buffTooltips[1] = { lines = { { leftText = "Well Fed" }, { leftText = state.food } } }
	ns.Scan()
	local reads, tooltips = state.auraReads, state.buffReads
	state.buffTooltips[2] = { lines = { { leftText = "Loading" }, { leftText = "Increases armor by 5" } } }
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads > reads and state.buffReads == tooltips + 1 and state.chats == 0)
	reads = state.auraReads
	state:event("BAG_UPDATE_DELAYED")
	assert(state.auraReads == reads)
end

do
	local ns, state = setup({ trackSleepingBagBuff = true })
	state.items = { { bagID = 0, slot = 1, itemID = 211527, stackCount = 1 } }
	state.itemTypes[211527] = { 15, 0 }
	C_Item.GetItemCooldown = function() return 0, 0, 1 end
	state:event("PLAYER_LOGIN")
	state:event("PLAYER_ENTERING_WORLD", true, false)
	state:event("BAG_UPDATE_DELAYED")
	assert(state.chats == 0 and not (ns.alertFrame and ns.alertFrame:IsShown()), "premature login bag reminder")
	state.auras = { { spellId = 429959, expirationTime = state.now + 7200 } }
	state:runExpiryTimer()
	assert(state.chats == 0 and not ns.GetSleepingBagStatus().auraComplete)
	state.auras = { { spellId = 429959, applications = 3, expirationTime = state.now + 7200 } }
	state:event("UNIT_AURA", "player")
	state:runTimers()
	assert(state.chats == 0 and not (ns.alertFrame and ns.alertFrame:IsShown()))
	state.auras = {}
	state:event("UNIT_AURA", "player")
	state:runTimers()
	assert(state.chats == 1 and ns.alertFrame:IsShown())
end

do
	local ns, state = setup({ trackSleepingBagBuff = true })
	state.items = { { bagID = 0, slot = 1, itemID = 211527, stackCount = 1 } }
	state.itemTypes[211527] = { 15, 0 }
	C_Item.GetItemCooldown = function() return 0, 0, 1 end
	state:event("PLAYER_LOGIN")
	state:event("PLAYER_ENTERING_WORLD", false, true)
	assert(state.chats == 0 and state.expiryTimer.delay == 2)
	state:runExpiryTimer()
	assert(state.chats == 1 and ns.alertFrame:IsShown())
end

local accountColor = { r = 0.2, g = 0.3, b = 0.4 }
local accountSettings = { chatAlerts = false, reminderMinutes = 4, screenColor = accountColor }
local migratedNs = setup(nil, accountSettings)
assert(not migratedNs.db.chatAlerts and migratedNs.db.reminderMinutes == 4)
migratedNs.db.screenColor.r = 0.9
assert(accountColor.r == 0.2 and ForeverSnackTrackDB == accountSettings)
local firstCharacterSettings = migratedNs.db
local secondCharacterNs = setup(nil, accountSettings)
secondCharacterNs.db.chatAlerts = true
assert(not firstCharacterSettings.chatAlerts and not accountSettings.chatAlerts)

local legacyNs = setup(nil, nil, { chatAlerts = false, reminderMinutes = 7 })
assert(not legacyNs.db.chatAlerts and legacyNs.db.reminderMinutes == 7)

local characterNs = setup({ chatAlerts = true }, { chatAlerts = false })
assert(characterNs.db.chatAlerts)

for _, repeatReminders in ipairs({ false, true }) do
	local ns, state = setup({ repeatReminders = repeatReminders })
	ns.Scan()
	local checkbox = ns.optionsPanel.screenCheckbox
	checkbox:SetChecked(false)
	checkbox.scripts.OnClick(checkbox)
	checkbox:SetChecked(true)
	checkbox.scripts.OnClick(checkbox)
	assert(ns.alertFrame:IsShown() and state.chats == 1)
	ns.optionsPanel.previewButton.scripts.OnClick()
	ns.Scan()
	assert(ns.alertFrame.isPreview and ns.alertFrame:IsShown())
	assert(not ns.alertFrame.eatButton:IsShown() and not ns.alertFrame.eatDropdownButton:IsShown())
	ns.optionsPanel.scripts.OnHide()
	assert(ns.alertFrame:IsShown() and not ns.alertFrame.isPreview and state.chats == 1)
	state.combat = true
	state:event("PLAYER_REGEN_DISABLED")
	assert(not ns.alertFrame:IsShown())
	state.combat = false
	state:event("PLAYER_REGEN_ENABLED")
	assert(ns.alertFrame:IsShown() and state.chats == 1)
	state.resting = true
	state:event("PLAYER_UPDATE_RESTING")
	assert(not ns.alertFrame:IsShown())
	state.resting = false
	state:event("PLAYER_UPDATE_RESTING")
	assert(ns.alertFrame:IsShown() and state.chats == 1)
	state.dead = true
	state:event("PLAYER_DEAD")
	assert(not ns.alertFrame:IsShown())
	ns.Scan()
	assert(not ns.alertFrame:IsShown() and state.chats == 1)
	state.dead = false
	state:event("PLAYER_ALIVE")
	assert(ns.alertFrame:IsShown() and state.chats == 1)
	state.dead = true
	state:event("PLAYER_DEAD")
	state.dead = false
	state:event("PLAYER_UNGHOST")
	assert(ns.alertFrame:IsShown() and state.chats == 1)
	ns.SnoozeReminders()
	state:event("PLAYER_REGEN_ENABLED")
	assert(not ns.alertFrame:IsShown())
	state.now = 160
	ns.Scan()
	assert(ns.alertFrame:IsShown())
	ns.DismissReminder()
	state:event("PLAYER_REGEN_ENABLED")
	state:event("PLAYER_UPDATE_RESTING")
	assert(not ns.alertFrame:IsShown())
end

local deadChatNs, deadChatState = setup({ repeatReminders = true, reminderMinutes = 1 })
deadChatNs.Scan()
deadChatState.now = 160
deadChatState.dead = true
deadChatState:event("PLAYER_DEAD")
deadChatState:event("BAG_UPDATE_DELAYED")
assert(deadChatState.chats == 2 and not deadChatNs.alertFrame:IsShown())
deadChatState.dead = false
deadChatState:event("PLAYER_ALIVE")
assert(deadChatState.chats == 2 and deadChatNs.alertFrame:IsShown())

local capNs, capState = setup()
capNs.Scan()
assert(capState.chats == 1 and capNs.alertFrame:IsShown())
capState.level = 60
capState:event("PLAYER_LEVEL_UP")
assert(capState.chats == 1 and not capNs.alertFrame:IsShown())
capNs.optionsPanel.previewButton.scripts.OnClick()
capNs.Scan()
assert(capNs.alertFrame.isPreview and capNs.alertFrame:IsShown())
capState.level = nil
local unknownLevelNs, unknownLevelState = setup()
unknownLevelState.level = nil
unknownLevelNs.Scan()
assert(unknownLevelState.chats == 1 and unknownLevelNs.alertFrame:IsShown())

local eatNs, eatState = setup()
eatState.items = {
	{ bagID = 0, slot = 1, itemID = 1, stackCount = 2 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
	{ bagID = 0, slot = 3, itemID = 3, stackCount = 1 },
}
eatState.itemNames = { [1] = "Roasted Fish", [2] = "Spiced Meat", [3] = "XP Trinket" }
eatState.foodsByItem = {
	[1] = "Increases experience from kills by 5%",
	[2] = "Increases experience from kills by 10%",
	[3] = "Increases experience from kills by 50%",
}
eatState.statLinesByItem = {
	[1] = {
		"Increases your Agility by 12",
		"Increases your Strength by 8",
		"+3 Stamina",
		"Increases your Spirit by 2",
		"Use: Restores 59 health and 145 mana over 18 sec and grants 2 Attack Power for 15 min",
		"+1 Spell Damage",
		"+2 Healing Power",
		"+150 Armor",
		"+1% Critical Strike Chance",
		"+15% Movement Speed",
		"+3 Fishing",
		"+15 Herbalism",
		"Requires level 30",
	},
	[2] = { "+5 Intellect", "Lasts 1 hour" },
	[3] = { "Increases your Strength by 99" },
}
eatState.itemTypes[3] = { 4, 1 }
eatNs.Scan()
assert(eatNs.alertFrame.eatButton:IsShown() and eatNs.alertFrame.eatDropdownButton:IsShown())
assert(eatNs.alertFrame.eatButton.template == "UIPanelButtonTemplate,InsecureActionButtonTemplate")
assert(eatNs.alertFrame.eatButton.size[1] == 96 and eatNs.alertFrame.eatButton.size[2] == 24)
assert(eatNs.alertFrame.eatButton.mouseEnabled == true)
assert(eatNs.alertFrame.eatButton.registeredClicks[1] == "LeftButtonUp")
assert(eatNs.alertFrame.eatButton:GetAttribute("useOnKeyDown") == false)
assert(eatNs.alertFrame.eatButton:GetAttribute("type1") == "macro")
assert(eatNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Spiced Meat")
assert(#eatState.usedItems == 0)
eatNs.alertFrame.eatDropdownButton.scripts.OnClick()
assert(eatState.dropdownAnchor == "ForeverSnackTrackAlertEatDropdownButton")
assert(#eatState.menuEntries == 2)
assert(eatState.menuEntries[1].text == "Spiced Meat (10%) - +5 Int")
assert(eatState.menuEntries[2].text == "Roasted Fish (5%) x2 - +8 Str, +12 Agi, +3 Sta, +2 Spi, +2 AP, +1 Spell, +2 Heal, +150 Armor, +1% Crit, +15% Move, +3 Fishing, +15 Herb")
eatState.items = {
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
	{ bagID = 0, slot = 3, itemID = 3, stackCount = 1 },
	{ bagID = 0, slot = 4, itemID = 1, stackCount = 2 },
}
eatState.menuEntries[2].func()
assert(eatNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Roasted Fish")
assert(eatNs.alertFrame.selectedFoodID == 1 and #eatState.usedItems == 0)
assert(eatNs.db.selectedFoodItemID == 1)
local reloadedFoodNs, reloadedFoodState = setup(eatNs.db)
reloadedFoodState.items = { { bagID = 0, slot = 1, itemID = 2, stackCount = 1 } }
reloadedFoodNs.Scan()
assert(reloadedFoodNs.alertFrame.selectedFoodID == 2)
assert(reloadedFoodNs.db.selectedFoodItemID == 1)
reloadedFoodState:event("BAG_UPDATE_DELAYED")
assert(reloadedFoodNs.alertFrame.selectedFoodID == 2)
assert(reloadedFoodNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use item 2")
assert(reloadedFoodNs.db.selectedFoodItemID == 1)
reloadedFoodState.items = {
	{ bagID = 0, slot = 1, itemID = 2, stackCount = 1 },
	{ bagID = 0, slot = 2, itemID = 1, stackCount = 1 },
}
reloadedFoodState:event("BAG_UPDATE_DELAYED")
assert(reloadedFoodNs.alertFrame.selectedFoodID == 1)
eatState.items = { { bagID = 0, slot = 2, itemID = 2, stackCount = 1 } }
eatState.menuEntries[2].func()
assert(eatNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Roasted Fish"
	and #eatState.usedItems == 0)

local debugNs, debugState = setup()
debugState.statLinesByItem[1] = { "Increases your Strength by 6" }
debugNs.DebugStatus()
local debugFoods = debugNs.GetAvailableFoods()
do
	local reads = debugState.bagReads
	assert(#debugFoods == 1 and debugNs.GetFoodStats(debugFoods[1])[1] == "+6 Str")
	assert(debugState.bagReads == reads + 1)
	assert(debugNs.GetFoodStats(debugFoods[1])[1] == "+6 Str" and debugState.bagReads == reads + 1)
end
local debugNegativeNs, debugNegativeState = setup()
debugNegativeState.foodTooltips[1] = { lines = {
	{ leftText = "Bread" }, { leftText = "Food" }, { leftText = "Use: Restores 20 health" },
} }
debugNegativeNs.DebugStatus()
debugNegativeNs.GetAvailableFoods()
assert(debugNegativeState.bagReads == 1)
local debugBuffNs, debugBuffState = setup()
debugBuffState.buff = "Well Fed"
debugBuffState.buffTooltips[1] = { lines = { { leftText = "Well Fed" } } }
debugBuffNs.DebugStatus()
local foundUnresolvedBuffCount = false
for _, message in ipairs(debugBuffState.messages) do
	if message:find("1 buff tooltip(s) unavailable or incomplete", 1, true) then
		foundUnresolvedBuffCount = true
		break
	end
end
assert(foundUnresolvedBuffCount)

local ns
for _, scale in ipairs({ 0.25, 0.5, 0.75, 1, 1.5 }) do
	ns = setup({ screenScale = scale })
	ns.Scan()
	UIParent.centerX, UIParent.centerY = 960, 540
	ns.alertFrame.centerX, ns.alertFrame.centerY = 1160 / scale, 640 / scale
	ns.alertFrame.scripts.OnDragStop(ns.alertFrame)
	assert(math.abs(ns.db.alertOffsetX - 200) < 0.001)
	assert(math.abs(ns.db.alertOffsetY - 100) < 0.001)
	ns.db.screenScale = 1.25
	ns.RefreshScreenAlert()
	assert(ns.alertFrame.point[4] == 160 and ns.alertFrame.point[5] == 80)
end

local state
ns, state = setup({ screenDuration = 5, repeatReminders = false })
ns.Scan()
state.now = 102
ns.HideScreenAlert()
ns.Scan()
assert(ns.alertFrame.remaining == 3 and state.chats == 1)
state.now = 106
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 4)
ns.Scan()
assert(not ns.alertFrame:IsShown() and state.chats == 1)

ns, state = setup()
state.partial = true
ns.Scan()
assert(state.chats == 0)
state.partial = false
state:event("BAG_UPDATE_DELAYED")
assert(state.chats == 1)

ns, state = setup()
state.foodTooltips[1] = { lines = { { leftText = "Roasted Fish" }, { leftText = "Food" } } }
ns.Scan()
assert(state.chats == 0 and state.bagReads == 1)
state.foodTooltips[1] = { lines = {
	{ leftText = "Roasted Fish" }, { leftText = "Food" },
	{ leftText = "Increases experience from kills by 5%" },
} }
ns.Scan()
assert(state.chats == 1 and state.bagReads == 2)

ns, state = setup()
state.itemNames[1] = "Goblin Deviled Clams"
state.foodTooltips[1] = { lines = {
	{ leftText = "Goblin Deviled Clams" },
	{ leftText = "Use: Restores 530 health over 24 sec. Must remain seated while eating. If you spend at least 10 sec eating, you will become well fed and gain 5 Stamina for 15 min. Additionally, experience gained from kills is increased by 5%. (1 Sec Cooldown)" },
} }
ns.Scan()
assert(ns.GetAvailableFoods()[1].bonusPercent == 5)
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Goblin Deviled Clams")

ns, state = setup()
state.items = {
	{ bagID = 0, slot = 1, itemID = 4457, stackCount = 10 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
}
state.itemNames[4457] = "Barbecued Buzzard Wing"
state.itemNames[2] = "Zesty Food"
state.onWingQuest = true
ns.Scan()
assert(ns.GetAvailableFoods()[1].itemID == 4457)
assert(ns.GetUsableFoods()[1].itemID == 2)
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Zesty Food")
ns.alertFrame.eatDropdownButton.scripts.OnClick()
assert(#state.menuEntries == 1 and state.menuEntries[1].text:find("Zesty Food", 1, true))
ns.db.selectedFoodItemID = 4457
ns.RefreshSelectedFood()
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Zesty Food")

ns, state = setup()
state.items = {
	{ bagID = 0, slot = 1, itemID = 4457, stackCount = 10 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
}
state.itemNames[4457] = "Barbecued Buzzard Wing"
state.itemNames[2] = "Zesty Food"
state.foodsByItem[4457] = "Increases experience from kills by 10%"
ns.Scan()
assert(ns.GetAvailableFoods()[1].itemID == 4457)

ns, state = setup()
state.items = { { bagID = 0, slot = 1, itemID = 4457, stackCount = 10 } }
state.itemNames[4457] = "Barbecued Buzzard Wing"
ns.Scan()
assert(ns.GetAvailableFoods()[1].itemID == 4457)
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Barbecued Buzzard Wing")
state.items[2] = { bagID = 0, slot = 2, itemID = 2, stackCount = 1 }
state.itemNames[2] = "Zesty Food"
state.onWingQuest = true
state:event("BAG_UPDATE_DELAYED")
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Zesty Food")

do
	local questNs, questState = setup({ selectedFoodItemID = 4457 })
	questState.items = {
		{ bagID = 0, slot = 1, itemID = 4457, stackCount = 6 },
		{ bagID = 0, slot = 2, itemID = 4457, stackCount = 5 },
	}
	questState.itemNames[4457] = "Barbecued Buzzard Wing"
	questState.onWingQuest = true
	questNs.Scan()
	assert(questNs.GetAvailableFoods()[1].count == 11)
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Barbecued Buzzard Wing")
	questState.items[2].stackCount = 4
	questState:event("BAG_UPDATE_DELAYED")
	assert(questNs.GetAvailableFoods()[1].count == 10 and #questNs.GetUsableFoods() == 0)
	assert(questNs.GetFoodSupply().count == 10)
	assert(not questNs.alertFrame.eatButton:IsShown())
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == nil)
	assert(questNs.db.selectedFoodItemID == 4457)
	questState.onWingQuest = false
	questState:event("QUEST_LOG_UPDATE")
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Barbecued Buzzard Wing")
	questState.onWingQuest = true
	questState:event("QUEST_LOG_UPDATE")
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == nil)
	questState.onWingQuest = false
	questState.combat = true
	questState:event("QUEST_LOG_UPDATE")
	questState.combat = false
	questState:event("PLAYER_REGEN_ENABLED")
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Barbecued Buzzard Wing")
	C_QuestLog = nil
	questNs.RefreshSelectedFood()
	assert(questNs.alertFrame.eatButton:GetAttribute("macrotext1") == nil)
end

ns, state = setup()
state.items = {
	{ bagID = 0, slot = 1, itemID = 1, stackCount = 1 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
}
state.foodTooltips[2] = { lines = { { leftText = "Bread" }, { leftText = "Food" } } }
ns.Scan()
assert(ns.alertFrame:IsShown())
assert(ns.alertFrame.eatButton:IsShown() and ns.alertFrame.eatDropdownButton:IsShown())
assert(#ns.GetAvailableFoods() == 1)

ns, state = setup()
state.buff = "Well Fed"
state.buffTooltips[1] = { lines = { { leftText = "Well Fed" } } }
ns.Scan()
assert(state.chats == 0 and state.buffReads == 1)
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Spell effect" },
	{ leftText = "Increases experience from kills by 5%" },
} }
ns.Scan()
assert(state.chats == 0 and state.buffReads == 2)

ns, state = setup()
state.auras = {
	{ spellId = 1, name = "Unresolved aura" },
	{ spellId = 2, name = "Kill XP" },
}
state.buffTooltips[1] = { lines = { { leftText = "Unresolved aura" }, { leftText = "Aura type" } } }
state.buffTooltips[1] = { lines = { { leftText = "Unresolved aura" } } }
state.spellDescriptions[1] = ""
state.buffTooltips[2] = { lines = {
	{ leftText = "Kill XP" }, { leftText = "Increases experience from kills by 10%" },
} }
ns.Scan()
assert(state.chats == 0 and (not ns.alertFrame or not ns.alertFrame:IsShown()))

ns, state = setup()
state.buff = "Campfire Nearby"
state.buffTooltips[1] = { lines = {
	{ leftText = "Campfire Nearby" },
	{ leftText = "The pleasant smoke of a campfire drifts in the air from somewhere nearby." },
} }
state.spellDescriptions[1] = ""
ns.Scan()
assert(state.chats == 1 and ns.alertFrame:IsShown() and state.buffReads == 1)
ns.Scan()
assert(state.chats == 1 and state.buffReads == 1)

ns, state = setup({ remindWhenNoFood = true })
state.foodTooltips[1] = { lines = {
	{ leftText = "Bread" }, { leftText = "Food" }, { leftText = "Use: Restores 20 health" },
} }
ns.Scan()
assert(state.chats == 1 and state.bagReads == 1)
state.foodTooltips[1] = { lines = {
	{ leftText = "Bread" }, { leftText = "Food" },
	{ leftText = "Increases experience from kills by 5%" },
} }
ns.Scan()
assert(state.chats == 1 and state.bagReads == 1)
state:event("GET_ITEM_INFO_RECEIVED", 1)
state:runTimers()
assert(state.chats == 2 and state.bagReads == 2)

ns, state = setup({ lowFoodThreshold = 1, screenMessage = "Custom screen alert" })
ns.Scan()
assert(state.chats == 1 and state.messages[1]:find("Low stock: Restock XP food.", 1, true))
assert(state.messages[1]:find("\nLow stock: Restock XP food.", 1, true))
assert(ns.alertFrame.text:GetText() == "Custom screen alert")
assert(ns.alertFrame.lowFoodText:GetText() == "Low stock: Restock XP food.")
assert(ns.alertFrame.size[2] > 148)
local alertPosition = ns.alertFrame.point
ns.SetLowFoodStatusText("Low stock: Restock XP food.")
assert(ns.alertFrame.point == alertPosition)
state.now = 160
ns.Scan()
assert(state.chats == 2 and not state.messages[2]:find("Low stock: Restock XP food.", 1, true))
state.items[1].stackCount = 2
state:event("BAG_UPDATE_DELAYED")
assert(state.chats == 2)
assert(ns.alertFrame.lowFoodText:GetText() == "")
state.items[1].stackCount = 1
state:event("BAG_UPDATE_DELAYED")
assert(state.chats == 3 and state.messages[3]:find("Low stock: Restock XP food.", 1, true))
assert(ns.alertFrame.lowFoodText:GetText() == "Low stock: Restock XP food.")
ns.optionsPanel.lowFoodThresholdSlider:SetValue(2)
ns.optionsPanel.lowFoodThresholdSlider.scripts.OnMouseUp()
assert(state.chats == 4 and state.messages[4]:find("Low stock: Restock XP food.", 1, true))

ns, state = setup({ screenIconMode = true, lowFoodThreshold = 2 })
assert(ns.db.screenIconMode and not ns.alertFrame)
ns.Scan()
assert(state.chats == 1 and state.messages[1]:find("Low stock: Restock XP food.", 1, true))
ns.alertFrame.eatButton.scripts.OnEnter()
local iconTooltipText = table.concat(GameTooltip.lines, "\n")
assert(iconTooltipText:find("Low stock: Restock XP food.", 1, true), iconTooltipText)

ns, state = setup({ lowFoodThreshold = 2 })
state.items = {
	{ bagID = 0, slot = 1, itemID = 1, stackCount = 1 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
}
state.foodTooltips[2] = { lines = { { leftText = "Loading food" } } }
ns.Scan()
assert(state.chats == 1 and not state.messages[1]:find("Low stock: Restock XP food.", 1, true))
assert(ns.alertFrame.lowFoodText:GetText() == "")

ns, state = setup({ lowFoodThreshold = 2 })
state.empty = true
ns.Scan()
assert(state.chats == 1 and state.messages[1]:find("Low stock: Restock XP food.", 1, true))
assert(ns.alertFrame.lowFoodText:GetText() == "Low stock: Restock XP food.")
state.now = 160
ns.Scan()
assert(state.chats == 1)

ns, state = setup({ lowFoodThreshold = 1 })
state.empty = true
ns.Scan()
assert(ns.alertFrame.lowFoodText:GetText() == "Low stock: Restock XP food.")

ns, state = setup({ lowFoodThreshold = 2, remindWhenNoFood = true })
state.empty = true
ns.Scan()
assert(state.chats == 1 and state.messages[1]:find("No XP food is in your bags", 1, true))
assert(not state.messages[1]:find("Low stock: Restock XP food.", 1, true))
assert(ns.alertFrame.lowFoodText:GetText() == "")

ns, state = setup({ lowFoodThreshold = 2 })
state.buff = "Well Fed"
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Increases experience from kills by 5%" },
} }
ns.Scan()
assert(state.chats == 0)
assert(not ns.alertFrame or ns.alertFrame.lowFoodText:GetText() == "")
state.buff = nil
state:event("UNIT_AURA", "player")
state:runTimers()
assert(state.chats == 1 and state.messages[1]:find("Low stock: Restock XP food.", 1, true),
	table.concat(state.messages, " | ") .. " (" .. state.chats .. " chat message(s))")

ns, state = setup({ lowFoodThreshold = 1 })
ns.DebugStatus()
local debugOutput = table.concat(state.messages, "\n")
assert(debugOutput:find("Low-stock threshold: 1; qualifying food count: 1 (complete).", 1, true), debugOutput)

ns, state = setup()
state.items[1] = { bagID = 0, slot = 1, itemID = 211527, stackCount = 1 }
state.itemNames[211527] = "Cozy Sleeping Bag"
state.auras = {
	{ name = "Well-Rested", spellId = 429959, applications = 1, duration = 7200, expirationTime = 7300 },
}
C_Item.GetItemCooldown = function(itemID)
	assert(itemID == 211527)
	return 100, 3600, 1, 1
end
SlashCmdList.FOREVERSNACKTRACK("debug sleepingbag")
local sleepingBagDebugOutput = table.concat(state.messages, "\n")
assert(sleepingBagDebugOutput:find("Bag: Cozy Sleeping Bag %(item 211527; bag 0, slot 1%)."),
	sleepingBagDebugOutput)
assert(sleepingBagDebugOutput:find("C_Item.GetItemCooldown: start=100 duration=3600 enabled=1 rate=1."),
	sleepingBagDebugOutput)
assert(sleepingBagDebugOutput:find(
	"Well-Rested aura: Well-Rested (spell 429959), stacks=1, duration=7200, expires in 7200 sec.", 1, true),
	sleepingBagDebugOutput)
assert(state.auraReads == 0)

do
	local restrictedNs, restrictedState = setup({ trackSleepingBagBuff = true })
	restrictedState.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
	restrictedState.itemTypes[211527] = { 15, 0 }
	C_Item.GetItemCooldown = function() return 0, 0, 1 end
	local getPlayerAura = C_UnitAuras.GetPlayerAuraBySpellID
	C_UnitAuras.GetPlayerAuraBySpellID = nil
	local status = restrictedNs.GetSleepingBagStatus()
	assert(not status.complete and not status.auraComplete)
	assert(restrictedNs.GetSleepingBagReminder(status, restrictedState.now) == nil)
	C_UnitAuras.GetPlayerAuraBySpellID = function() error("aura access is restricted") end
	status = restrictedNs.GetSleepingBagStatus()
	assert(not status.complete and not status.auraComplete)
	assert(restrictedNs.GetSleepingBagReminder(status, restrictedState.now) == nil)
	C_UnitAuras.GetPlayerAuraBySpellID = getPlayerAura
	restrictedState.auras = {
		{ spellId = 429959, name = "Well-Rested", applications = 2, duration = 7200, expirationTime = 7300 },
	}
	local originalSecretCheck = issecretvalue
	issecretvalue = function(value) return value == 7200 end
	status = restrictedNs.GetSleepingBagStatus()
	assert(not status.complete and not status.auraComplete)
	issecretvalue = originalSecretCheck
	restrictedState.combat = true
	restrictedState.blockAuraIndex = true
	restrictedNs.Scan()
	assert(restrictedState.auraReads == 0 and restrictedState.chats == 0)
	restrictedState.combat = false
	restrictedState.auras = {}
	restrictedState.items = { restrictedState.items[1] }
	restrictedState:event("BAG_UPDATE_DELAYED")
	assert(restrictedState.auraReads == 0 and restrictedState.chats == 0)
	C_Secrets = nil
	restrictedNs.Scan()
	assert(restrictedState.chats == 0)
	restrictedState.blockAuraIndex = false
	restrictedNs.Scan()
	assert(restrictedState.chats == 1)
	status = restrictedNs.GetSleepingBagStatus()
	assert(status.complete and status.auraComplete and status.stacks == 0)
end

ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
state.itemNames[211527] = "Cozy Sleeping Bag"
state.itemTypes[211527] = { 15, 0 }
state.auras = {}
C_Item.GetItemCooldown = function() return 0, 0, 1 end
state.auraReads = 0
state.blockAuraIndex = true
local sleepingBagStatus = ns.GetSleepingBagStatus()
state.blockAuraIndex = false
assert(sleepingBagStatus.complete and sleepingBagStatus.bagPresent and sleepingBagStatus.cooldownReady)
assert(sleepingBagStatus.stacks == 0)
assert(state.auraReads == 0)
assert(ns.GetSleepingBagReminder(sleepingBagStatus, state.now) == "build-stacks")
C_Item.GetItemCooldown = function() return state.now, 3600, 1 end
sleepingBagStatus = ns.GetSleepingBagStatus()
assert(not sleepingBagStatus.cooldownReady and sleepingBagStatus.cooldownRemaining == 3600)
assert(ns.GetSleepingBagReminder(sleepingBagStatus, state.now) == nil)
C_Item.GetItemCooldown = function() return 0, 0, 1 end
state.auras = {
	{ name = "Well-Rested", spellId = 429959, applications = 2, duration = 7200, expirationTime = 7300 },
}
state.resting = true
SlashCmdList.FOREVERSNACKTRACK("bag")
state.blockAuraIndex = true
local scanSucceeded, scanError = pcall(ns.Scan)
state.blockAuraIndex = false
assert(scanSucceeded, scanError)
assert(state.chats == 2 and state.messages[2]:find("build Well%-Rested stacks"),
	table.concat(state.messages, " | "))
assert(ns.alertFrame:IsShown() and ns.alertFrame.eatButton:IsShown())
assert(ns.alertFrame.eatButton:GetText() == "Unroll Bag")
assert(ns.alertFrame.eatButton:GetAttribute("type1") == "macro")
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Cozy Sleeping Bag")
state:event("BAG_UPDATE_DELAYED")
state:event("GET_ITEM_INFO_RECEIVED", 1)
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Cozy Sleeping Bag")
assert(ns.alertFrame.eatButton:GetText() == "Unroll Bag")
assert(not ns.alertFrame.eatDropdownButton:IsShown())
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 2/3"))
for milestone = 1, 3 do
	local marker = ns.sleepingBagTimeline.milestones[milestone]
	assert(marker.label.point[2] == marker.marker and marker.label.point[3] == "BOTTOM")
end
state.now = 120
ns.sleepingBagTimeline.scripts.OnUpdate(ns.sleepingBagTimeline, 1)
assert(ns.sleepingBagTimeline.label:GetText():find("Next stack 00:40"))
state.resting = false
ns.Scan()
assert(not ns.sleepingBagTimeline or not ns.sleepingBagTimeline:IsShown())
state.now = 200
state.resting = true
ns.Scan()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Next stack 01:00"))
state.auras[1].applications = 3
state.auras[1].expirationTime = 7400
state.now = 260
state:event("UNIT_AURA", "player")
state:runTimers()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 3/3  |  Refresh in 01:00"))
sleepingBagStatus = ns.GetSleepingBagStatus()
assert(ns.GetSleepingBagReminder(sleepingBagStatus, state.now) == nil)
state.auras[1].expirationTime = state.now + 590
sleepingBagStatus = ns.GetSleepingBagStatus()
assert(ns.GetSleepingBagReminder(sleepingBagStatus, state.now) == "refresh")

C_Item.GetItemCooldown = function() return 0, 0, 1 end
ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.empty = true
state.resting = true
state.auras = {}
ns.Scan()
assert(not ns.sleepingBagTimeline or not ns.sleepingBagTimeline:IsShown())
SlashCmdList.FOREVERSNACKTRACK("bag")
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 0/3"))
SlashCmdList.FOREVERSNACKTRACK("bag")
assert(not ns.sleepingBagTimeline:IsShown())
state.auras = {
	{ name = "Well-Rested", spellId = 429959, applications = 1, duration = 7200, expirationTime = 7400 },
}
state:event("UNIT_AURA", "player")
state:runTimers()
assert(not ns.sleepingBagTimeline:IsShown())
SlashCmdList.FOREVERSNACKTRACK("bag")
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 1/3"))
state.resting = false
state.position = { x = 300, y = 300, mapID = 1 }
state:event("PLAYER_STARTED_MOVING", "player")
state.resting = true
ns.Scan()
assert(not ns.sleepingBagTimeline:IsShown())
state.position = { x = 10, y = 20, mapID = 1 }
ns.Scan()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 1/3"))

ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.empty = true
state.resting = true
state.auras = {}
ns.Scan()
state.auras = {
	{ name = "Well-Rested", spellId = 429959, applications = 1, duration = 7200, expirationTime = 7400 },
}
state:event("UNIT_AURA", "player")
state:runTimers()
assert(not ns.sleepingBagTimeline or not ns.sleepingBagTimeline:IsShown())

ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
state.itemNames[211527] = "Cozy Sleeping Bag"
C_Item.GetItemCooldown = function() return 0, 0, 1 end
ns.Scan()
state:event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-guid", 429961, 1, "Unroll Bag")
state.resting = true
state:event("PLAYER_UPDATE_RESTING")
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 0/3"))

ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
state.itemTypes[211527] = { 15, 0 }
C_Item.GetItemCooldown = function() return 0, 0, 1 end
state.resting = false
ns.Scan()
C_Item.GetItemCooldown = function() return state.now, 3600, 1 end
state.resting = false
state:event("BAG_UPDATE_COOLDOWN")
assert(not ns.sleepingBagTimeline or not ns.sleepingBagTimeline:IsShown())
state:event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-guid", 429961, 1, "Unroll Bag")
state.resting = true
state:event("PLAYER_UPDATE_RESTING")
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 0/3"))
state.resting = false
state.position = { x = 300, y = 300, mapID = 1 }
state:event("PLAYER_STARTED_MOVING", "player")
state.resting = true
ns.Scan()
assert(not ns.sleepingBagTimeline:IsShown())
state.position = { x = 10, y = 20, mapID = 1 }
ns.Scan()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 0/3"))

C_Item.GetItemCooldown = function() return 0, 0, 1 end
ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.empty = true
C_Item.GetItemCooldown = function() return state.now, 3600, 1 end
state.auras = {}
state.resting = true
ns.Scan()
assert(not ns.sleepingBagTimeline or not ns.sleepingBagTimeline:IsShown())
SlashCmdList.FOREVERSNACKTRACK("bag")
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 0/3"))
state.auras = {
	{ name = "Well-Rested", spellId = 429959, applications = 1, duration = 7200, expirationTime = 7400 },
}
state:event("UNIT_AURA", "player")
state:runTimers()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 1/3"))
sleepingBagStatus = ns.GetSleepingBagStatus()
assert(sleepingBagStatus.complete and not sleepingBagStatus.bagPresent)
assert(not sleepingBagStatus.cooldownReady and sleepingBagStatus.cooldownRemaining == 3600)
assert(ns.GetSleepingBagReminder(sleepingBagStatus, state.now) == nil)
assert(ns.sleepingBagTimeline:IsShown())
state.resting = false
state.position = { x = 300, y = 300, mapID = 1 }
state:event("PLAYER_STARTED_MOVING", "player")
assert(not ns.sleepingBagTimeline:IsShown())
state.resting = true
state:event("PLAYER_UPDATE_RESTING")
assert(not ns.sleepingBagTimeline:IsShown())
state.auras[1].applications = 1
state:event("UNIT_AURA", "player")
state:runTimers()
assert(not ns.sleepingBagTimeline:IsShown())
state.position = { x = 10, y = 20, mapID = 1 }
ns.Scan()
assert(ns.sleepingBagTimeline:IsShown())
assert(ns.sleepingBagTimeline.label:GetText():find("Well%-Rested 1/3"))

ns, state = setup({ trackSleepingBagBuff = true, remindWhileResting = true })
state.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
state.itemNames[211527] = "Cozy Sleeping Bag"
C_Item.GetItemCooldown = function() return 0, 0, 1 end
ns.Scan()
ns.RecordSleepingBagPlacement()
C_Item.GetItemCooldown = function() return state.now, 3600, 1 end
state.resting = true
state:event("PLAYER_UPDATE_RESTING")
assert(ns.sleepingBagTimeline:IsShown())
state.position = { x = 300, y = 300, mapID = 1 }
state:event("PLAYER_ENTERING_WORLD")
assert(not ns.sleepingBagTimeline:IsShown())
assert(not ns.GetSleepingBagStatus().restSessionActive)
state.combat = true
ns.Scan()
assert(not ns.sleepingBagTimeline:IsShown())
state.combat = false
state.flying = true
ns.Scan()
assert(not ns.sleepingBagTimeline:IsShown())
state.flying = false
state.onTaxi = true
ns.UpdateSleepingBagTimeline({ auraComplete = true, restSessionActive = true, resting = true, stacks = 1 }, true)
assert(not ns.sleepingBagTimeline:IsShown())
state.onTaxi = false
state.dead = true
ns.Scan()
assert(not ns.sleepingBagTimeline:IsShown())

ns, state = setup({ trackSleepingBagBuff = true, screenIconMode = true, remindWhileResting = true })
state.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
state.itemTypes[211527] = { 15, 0 }
state.itemNames[211527] = "Cozy Sleeping Bag"
C_Item.GetItemCooldown = function() return 0, 0, 1 end
state.auras = {}
ns.Scan()
assert(state.chats == 1 and ns.alertFrame.alertKind == "sleeping-bag")
assert(ns.alertFrame.iconTexture.texture == "Interface\\Icons\\INV_Misc_Bag_10")
assert(ns.alertFrame.eatButton:GetAttribute("type1") == "macro")
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Cozy Sleeping Bag")
state:event("BAG_UPDATE_DELAYED")
state:event("GET_ITEM_INFO_RECEIVED", 1)
assert(ns.alertFrame.eatButton:GetAttribute("macrotext1") == "/use Cozy Sleeping Bag")
ns.alertFrame.eatButton.scripts.PostClick(ns.alertFrame.eatButton, "RightButton")
assert(#state.menuEntries == 6)
assert(state.menuEntries[1].text == "Snooze (1 min)")
assert(state.menuEntries[5].text == "Snooze (30 min)")
ns.alertFrame.eatButton.scripts.OnEnter()
assert(not table.concat(GameTooltip.lines, "\n"):find("Food supply:", 1, true))

ns, state = setup({ remindWhenNoFood = true })
ITEM_SPELL_TRIGGER_ONUSE = "Use: %s"
state.foodTooltips[1] = { lines = {
	{ leftText = "Bread" }, { leftText = "Food" }, { leftText = "Use: Restores 20 health" },
} }
ns.Scan()
assert(state.chats == 1 and state.bagReads == 1)

ns, state = setup()
ns.Scan()
assert(state.bagReads == 1)
ns.GetAvailableFoods()
ns.GetAvailableFoods()
assert(state.bagReads == 1)
state.items = {
	{ bagID = 0, slot = 1, itemID = 1, stackCount = 1 },
	{ bagID = 0, slot = 2, itemID = 2, stackCount = 1 },
}
state.foodsByItem[2] = "Increases experience from kills by 10%"
state:event("BAG_UPDATE_DELAYED")
assert(state.bagReads == 2)
assert(#ns.GetAvailableFoods() == 2)
state.now = 160
ns.Scan()
assert(state.bagReads == 4)
ns.GetAvailableFoods()
assert(state.bagReads == 4)

ns, state = setup()
state.buff = "Well Fed"
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Restores health" },
} }
state.spellDescriptions[1] = "Restores health."
ns.Scan()
assert(state.chats == 1 and state.buffReads == 1)
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Spell effect" },
	{ leftText = "Increases experience from kills by 5%" },
} }
state:event("UNIT_AURA", "player")
state:runTimers()
assert(state.chats == 1 and state.buffReads == 2 and not ns.alertFrame:IsShown())

ns, state = setup()
ns.Scan()
state.auraReads = 0
for _ = 1, 5 do
	state:event("UNIT_AURA", "player")
end
assert(state.auraReads == 0 and #state.pendingTimers == 1)
state:runTimers()
assert(state.auraReads == 1)
state:event("UNIT_AURA", "player")
state:runTimers()
assert(state.auraReads == 2)

state.buff = "Well Fed"
state:event("UNIT_AURA", "player")
state.buff = "Increases experience from kills by 5%"
state:event("UNIT_AURA", "player")
state:runTimers()
assert(not ns.alertFrame:IsShown())

for _, classification in ipairs({ { 4, 1 }, { 0, 1 } }) do
	ns, state = setup()
	state.classID, state.subclassID = classification[1], classification[2]
	ns.Scan()
	assert(state.chats == 0)
end

ns, state = setup({ remindWhenNoFood = true })
state.food = RETRIEVING_ITEM_INFO
ns.Scan()
assert(state.chats == 0)
state.classID, state.subclassID = nil, nil
ns.Scan()
assert(state.chats == 0)
state.classID, state.subclassID = 0, 5
state.food = "Increases experience from kills by 5%"
state:event("GET_ITEM_INFO_RECEIVED", 1)
state:runTimers()
assert(state.chats == 1)
state.empty, state.buff = true, "Increases experience from kills by 5%"
state:event("BAG_UPDATE_DELAYED")
assert(not ns.alertFrame:IsShown())
ns.optionsPanel.previewButton.scripts.OnClick()
ns.Scan()
assert(ns.alertFrame:IsShown() and ns.alertFrame.isPreview)
ns.optionsPanel.scripts.OnHide()
assert(not ns.alertFrame:IsShown())

ns, state = setup({ remindWhenNoFood = true })
state.empty = true
ns.Scan()
assert(ns.alertFrame:IsShown())
assert(not ns.alertFrame.eatButton:IsShown() and not ns.alertFrame.eatDropdownButton:IsShown())

local noDropdownNs = setup({ missingDropdownApis = true })
noDropdownNs.Scan()
noDropdownNs.alertFrame.eatDropdownButton.scripts.OnClick()
assert(noDropdownNs.alertFrame:IsShown())

setup({ locale = "enUS" })
local missingKeyOK, missingEnglishKey = pcall(function() return ForeverSnackTrackL.missingKey end)
assert(missingKeyOK and missingEnglishKey == nil)
local localeNs = setup({ locale = "deDE" })
local germanChatOption = ForeverSnackTrackL.chatOption
ForeverSnackTrackLocales.deDE.noFoodOption = nil
assert(germanChatOption == "Chatnachricht")
assert(ForeverSnackTrackL.noFoodOption == ForeverSnackTrackLocales.enUS.noFoodOption)

local xpTooltipCases = {
	{ locale = "enUS", text = "Additionally, experience gained from kills is increased by 5%." },
	{ locale = "enGB", text = "Additionally, experience gained from kills is increased by 5%." },
	{ locale = "deDE", text = "Außerdem wird die durch Siege erhaltene Erfahrung um 5% erhöht." },
	{ locale = "esES", text = "Además, la experiencia obtenida al matar enemigos aumenta un 5%." },
	{ locale = "esMX", text = "Además, la experiencia obtenida al matar enemigos aumenta un 5%." },
	{ locale = "frFR", text = "L’expérience que vous gagnez en éliminant des adversaires est également augmentée de 5 %." },
	{ locale = "itIT", text = "Additionally, experience gained from kills is increased by 5%." },
	{ locale = "ptBR", text = "Além disso, a experiência obtida com os abates é aumentada em 5%." },
	{ locale = "ruRU", text = "Опыт, получаемый за убийства, увеличивается на 5%." },
	{ locale = "koKR", text = "처치로 얻는 경험치가 5% 증가합니다." },
	{ locale = "zhCN", text = "此外，击杀获得的经验提高5%。" },
	{ locale = "zhTW", text = "此外，擊殺獲得的經驗提高5%。" },
}
for _, testCase in ipairs(xpTooltipCases) do
	local localizedNs, localizedState = setup({ locale = testCase.locale })
	localizedState.foodTooltips[1] = { lines = {
		{ leftText = "Food" },
		{ leftText = testCase.text },
	} }
	localizedNs.Scan()
	assert(localizedState.chats == 1, testCase.locale)
	assert(localizedNs.GetAvailableFoods()[1].bonusPercent == 5, testCase.locale)
end

ns, state = setup()
assert(ns.db.buffExpiryWarningMinutes == 5)
assert(ns.db.lowFoodThreshold == 0)
assert(ns.db.trackSleepingBagBuff == false)
assert(ns.optionsPanel.supplyText.point[4] == 340 and ns.optionsPanel.supplyText.point[5] == -200)
ns.optionsPanel.sleepingBagCheckbox:SetChecked(true)
ns.optionsPanel.sleepingBagCheckbox.scripts.OnClick(ns.optionsPanel.sleepingBagCheckbox)
assert(ns.db.trackSleepingBagBuff)
ns.optionsPanel.sleepingBagCheckbox:SetChecked(false)
ns.optionsPanel.sleepingBagCheckbox.scripts.OnClick(ns.optionsPanel.sleepingBagCheckbox)
assert(not ns.db.trackSleepingBagBuff)

ns, state = setup()
assert(ns.db.buffExpiryWarningMinutes == 5)
ns.optionsPanel.lowFoodThresholdSlider:SetValue(4)
assert(ns.db.lowFoodThreshold == 4)
assert(ns.optionsPanel.lowFoodThresholdSlider.scripts.OnMouseUp)
ns.optionsPanel.buffExpirySlider:SetValue(1)
assert(ns.db.buffExpiryWarningMinutes == 1)
ns.optionsPanel.buffExpirySlider:SetValue(5)
assert(ns.optionsPanel.buffExpirySlider.scripts.OnMouseUp)
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 220
ns.Scan()
assert(state.chats == 1 and state.messages[1]:find("expires in about 2 min", 1, true),
	table.concat(state.messages, " | ") .. " (" .. state.chats .. " chat message(s); "
		.. state.auraReads .. " aura read(s); " .. state.buffReads .. " buff tooltip read(s))")
assert(not ns.alertFrame)
ns.Scan()
assert(state.chats == 1)
state.auraExpirationTime = 500
state.now = 160
state:event("UNIT_AURA", "player")
state:runTimers()
assert(state.chats == 1)
state.now = 220
ns.Scan()
assert(state.chats == 2 and state.messages[2]:find("expires in about 5 min", 1, true))

ns, state = setup()
state.auras = {
	{ spellId = 1, name = "Timed XP", expirationTime = 220 },
	{ spellId = 2, name = "Permanent XP", expirationTime = 0 },
}
state.buffTooltips[1] = { lines = { { leftText = "Timed XP" }, { leftText = "Increases experience from kills by 5%" } } }
state.buffTooltips[2] = { lines = { { leftText = "Permanent XP" }, { leftText = "Increases experience from kills by 5%" } } }
ns.Scan()
assert(state.chats == 0)

ns, state = setup({ buffExpiryWarningMinutes = 0 })
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 400
ns.Scan()
assert(state.chats == 0)
ns.optionsPanel.buffExpirySlider:SetValue(5)
ns.optionsPanel.buffExpirySlider.scripts.OnMouseUp()
assert(state.chats == 1 and state.messages[1]:find("expires in about 5 min", 1, true))

ns, state = setup({ buffExpiryWarningMinutes = 0 })
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 200
ns.Scan()
assert(state.chats == 0)

ns, state = setup({ buffExpiryWarningMinutes = 1 })
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 220
ns.Scan()
assert(state.chats == 0 and state.expiryTimer and state.expiryTimer.delay == 60)
state:runExpiryTimer()
assert(state.chats == 1 and state.messages[1]:find("expires in about 1 min", 1, true))

ns, state = setup()
ns.SnoozeReminders()
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 220
ns.Scan()
assert(state.chats == 0)
state.now = 160
ns.Scan()
assert(state.chats == 1)

ns, state = setup()
state.combat = true
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 220
ns.Scan()
assert(state.chats == 0)
state.combat = false
state:event("PLAYER_REGEN_ENABLED")
assert(state.chats == 1)

ns, state = setup({ chatAlerts = false, screenAlerts = true })
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 200
ns.Scan()
assert(state.chats == 0 and not ns.alertFrame)

ns, state = setup({ screenAlerts = false })
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 200
ns.Scan()
assert(state.chats == 1 and not ns.alertFrame)

ns, state = setup()
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = 220
ns.DebugStatus()
local foundBuffExpiry = false
for _, message in ipairs(state.messages) do
	if message:find("expires in 2 min", 1, true) then
		foundBuffExpiry = true
		break
	end
end
assert(foundBuffExpiry)

for _, iconMode in ipairs({ false, true }) do
	ns, state = setup({ screenScale = 0.25, screenIconMode = iconMode, repeatReminders = false })
	state.itemNames[1] = "Longjaw Mud Snapper"
	state.statLinesByItem[1] = { "+5 Strength" }
	ns.Scan()
	local frame = ns.alertFrame
	assert(ns.db.screenScale == 0.25 and frame.scale == 0.25)
	assert(frame.size[1] == (iconMode and 48 or 460))
	assert(frame.size[2] == (iconMode and 48 or 148))
	assert(frame.text:IsShown() ~= iconMode and frame.iconTexture:IsShown() == iconMode)
	assert(frame.eatButton:GetAttribute("type1") == "macro")
	assert(frame.eatButton:GetAttribute("type2") == "none")
	assert(frame.iconTexture.texture == "Interface\\Icons\\INV_Misc_Food_15")
	if iconMode then
		frame.eatButton.scripts.OnEnter()
		assert(GameTooltip.shown)
		assert(table.concat(GameTooltip.lines, " "):find("Longjaw Mud Snapper (5%) x1", 1, true))
		assert(table.concat(GameTooltip.lines, " "):find("+5 Str", 1, true))
		frame.eatButton.scripts.OnLeave()
		assert(not GameTooltip.shown)
		frame.eatButton.scripts.PostClick(frame.eatButton, "RightButton")
		assert(#state.menuEntries == 8 and state.dropdownAnchor == "ForeverSnackTrackAlertEatButton")
		assert(state.menuEntries[2].text == "Snooze (1 min)")
		assert(state.menuEntries[6].text == "Snooze (30 min)")
		state.menuEntries[2].func()
		assert(not frame:IsShown())
		state.now = 160
		ns.Scan()
		assert(frame:IsShown() and state.chats == 2)
		state.combat = true
		state:event("PLAYER_REGEN_DISABLED")
		assert(not frame:IsShown())
		state.combat = false
		state:event("PLAYER_REGEN_ENABLED")
		assert(frame:IsShown() and state.chats == 2)
		state.resting = true
		state:event("PLAYER_UPDATE_RESTING")
		assert(not frame:IsShown())
		state.resting = false
		state:event("PLAYER_UPDATE_RESTING")
		assert(frame:IsShown() and state.chats == 2)
		frame.centerX, frame.centerY = 400, 200
		frame.eatButton.scripts.OnDragStart()
		frame.eatButton.scripts.OnDragStop()
		assert(ns.db.alertOffsetX == 100 and ns.db.alertOffsetY == 50)
		state.dead = true
		state:event("PLAYER_DEAD")
		assert(not frame:IsShown())
		state.dead = false
		state:event("PLAYER_ALIVE")
		assert(frame:IsShown() and state.chats == 2)
		frame.eatButton.scripts.PostClick(frame.eatButton, "RightButton")
		state.menuEntries[3].func()
		ns.Scan()
		assert(not frame:IsShown())
	end
	ns.optionsPanel.previewButton.scripts.OnClick()
	assert(frame.isPreview and frame:IsShown())
	assert(frame.eatButton:GetAttribute("type1") == nil)
	assert(not frame.snoozeButton:IsShown() and not frame.eatDropdownButton:IsShown())
	if iconMode then
		state.menuEntries = {}
		frame.eatButton.scripts.PostClick(frame.eatButton, "RightButton")
		assert(#state.menuEntries == 0)
	end
end

for _, alertCase in ipairs({
	{ alertKind = "food", settings = {} },
	{ alertKind = "sleeping-bag", settings = { trackSleepingBagBuff = true, remindWhileResting = true } },
}) do
	local alertNs, alertState = setup(alertCase.settings)
	if alertCase.alertKind == "sleeping-bag" then
		alertState.items[2] = { bagID = 0, slot = 2, itemID = 211527, stackCount = 1 }
		alertState.itemTypes[211527] = { 15, 0 }
		alertState.auras = {}
		C_Item.GetItemCooldown = function() return 0, 0, 1 end
	end
	alertNs.Scan()
	local frame = alertNs.alertFrame
	assert(frame.alertKind == alertCase.alertKind and frame.snoozeDropdownButton:IsShown())
	frame.snoozeDropdown.initialize(frame.snoozeDropdown, 1)
	assert(#alertState.menuEntries == 6)
	local selectedLongSnooze = false
	for _, entry in ipairs(alertState.menuEntries) do
		if entry.text == "Snooze (30 min)" then
			entry.func()
			selectedLongSnooze = true
			break
		end
	end
	assert(selectedLongSnooze and alertNs.db.snoozeMinutes == 1)
	alertState.now = alertState.now + 5 * 60
	alertNs.Scan()
	assert(alertState.chats == 1)
	alertState.now = alertState.now + 26 * 60
	alertNs.Scan()
	assert(alertState.chats == 2 and alertNs.db.snoozeMinutes == 1)
end

ns, state = setup({ screenDuration = 5, repeatReminders = false })
ns.Scan()
local modeCheckbox = ns.optionsPanel.iconCheckbox
modeCheckbox:SetChecked(true)
modeCheckbox.scripts.OnClick(modeCheckbox)
assert(ns.db.screenIconMode and ns.alertFrame.remaining == 5 and state.chats == 1)
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 2)
ns.optionsPanel.scaleSlider:SetValue(25)
assert(ns.alertFrame.remaining == 3 and ns.db.screenScale == 0.25 and state.chats == 1)
modeCheckbox:SetChecked(false)
modeCheckbox.scripts.OnClick(modeCheckbox)
assert(ns.alertFrame.remaining == 3 and ns.alertFrame.size[1] == 460)
state.now = 106
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 4)
modeCheckbox:SetChecked(true)
modeCheckbox.scripts.OnClick(modeCheckbox)
ns.Scan()
assert(not ns.alertFrame:IsShown() and state.chats == 1)
local savedSettings = ns.db
local savedNs = setup(savedSettings)
assert(savedNs.db.screenScale == 0.25 and savedNs.db.screenIconMode)
savedNs.db.screenIconMode = true
local savedIconNs = setup(savedNs.db)
assert(savedIconNs.db.screenIconMode and savedIconNs.db.screenScale == 0.25)

ns, state = setup({ repeatReminders = false })
ns.Scan()
local flightFrame = ns.alertFrame
state:event("PLAYER_LOGIN")
state.speed = 7
state.speedIsSecret = true
assert(not ns.IsPlayerMoving())
state:runTicker(0.25)
state.speedIsSecret = false
assert(ns.IsPlayerMoving())
state.flying = true
state:runTicker(0.25)
assert(not flightFrame:IsShown() and state.chats == 1)
ns.Scan()
assert(not flightFrame:IsShown() and state.chats == 1)
state.flying = false
state:runTicker(0.25)
assert(flightFrame:IsShown() and state.chats == 1)
state.onTaxi = true
state:runTicker(0.25)
assert(not flightFrame:IsShown() and state.chats == 1)
ns.Scan()
assert(not flightFrame:IsShown() and state.chats == 1)
state.onTaxi = false
state:runTicker(0.25)
assert(flightFrame:IsShown() and state.chats == 1)

ns, state = setup({ screenIconMode = true, screenDuration = 5 })
local originalHook = hooksecurefunc
local originalItemUpdate = ContainerFrameItemButton_Update
hooksecurefunc = function() error("Alert must not hook bag item buttons") end
ContainerFrameItemButton_Update = function() end
EUI_Bags = { RegisterItemOverlayIcon = function() error("Alert must not register bag overlays") end }
ns.Scan()
assert(ns.alertFrame.iconGlow:IsShown())
assert(ns.alertFrame.strata == "LOW" and ns.alertFrame:GetFrameLevel() == 1)
assert(ns.alertFrame.iconGlow.vertexColor[4] == 1)
local glow = ns.alertFrame.iconGlow
assert(glow.texCoord[1] == 0.15 and glow.texCoord[2] == 0.85)
assert(glow.texCoord[3] == 0.15 and glow.texCoord[4] == 0.85)
assert(glow.point[4] > 0 and glow.point[5] < 0)
do
	local panel, frame = ns.optionsPanel, ns.alertFrame
	local function selectGlow(index, label)
		ToggleDropDownMenu(1, nil, panel.glowDropdown)
		local entry = assert(state.menuEntries[index])
		assert(entry.text == label)
		entry.func()
	end
	assert(ns.db.iconGlowMode == "outside" and panel.glowDropdown:IsShown())
	local remaining = frame.remaining
	selectGlow(2, "Inside")
	assert(glow:IsShown() and glow.point[4] == 0 and glow.point[5] == 0 and frame.remaining == remaining)
	selectGlow(1, "Off")
	local phase = frame.glowPhase
	frame.scripts.OnUpdate(frame, 0.1)
	assert(not glow:IsShown() and frame.glowPhase == phase and frame.remaining < remaining)
	panel.iconCheckbox:SetChecked(false)
	panel.iconCheckbox.scripts.OnClick(panel.iconCheckbox)
	assert(not panel.glowDropdown:IsShown() and not panel.glowLabel:IsShown())
	panel.iconCheckbox:SetChecked(true)
	panel.iconCheckbox.scripts.OnClick(panel.iconCheckbox)
	assert(panel.glowDropdown:IsShown() and ns.db.iconGlowMode == "off" and not glow:IsShown())
	selectGlow(3, "Outside")
	assert(glow:IsShown() and glow.point[4] == 14 and glow.point[5] == -14 and state.chats == 1)
end
local originalPairs = pairs
local originalItemInfo = C_Container.GetContainerItemInfo
pairs = function(value)
	assert(value ~= _G, "Alert updates must not scan global UI frames")
	return originalPairs(value)
end
C_Container.GetContainerItemInfo = function() error("Alert updates must not read bag items") end
ns.alertFrame.glowPhase = 0
ns.alertFrame.glowUpdateElapsed = 0
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 0.6)
assert(math.abs(ns.alertFrame.iconGlow.alpha - 0.25) < 0.001)
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 0.6)
assert(math.abs(ns.alertFrame.iconGlow.alpha - 1) < 0.001)
for tick = 1, 120 do
	ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 1 / 60)
end
assert(state.chats == 1)
ns.db.screenIconMode = false
ns.RefreshAlertMode()
assert(not ns.alertFrame.iconGlow:IsShown())
assert(ns.alertFrame.strata == "LOW" and ns.alertFrame:GetFrameLevel() == 1)
local phase = ns.alertFrame.glowPhase
ns.alertFrame.scripts.OnUpdate(ns.alertFrame, 0.5)
assert(ns.alertFrame.glowPhase == phase)
ns.HideScreenAlert()
assert(not ns.alertFrame:IsShown())
pairs = originalPairs
C_Container.GetContainerItemInfo = originalItemInfo
hooksecurefunc = originalHook
ContainerFrameItemButton_Update = originalItemUpdate
EUI_Bags = nil

ns, state = setup({ screenIconMode = true, remindWhenNoFood = true })
state.empty = true
ns.Scan()
assert(ns.alertFrame.eatButton:IsShown() and ns.alertFrame.eatButton:GetAttribute("type1") == nil)
ns.alertFrame.eatButton.scripts.PostClick(ns.alertFrame.eatButton, "RightButton")
assert(#state.menuEntries == 7)
assert(state.menuEntries[1].text == "Snooze (1 min)")
assert(state.menuEntries[5].text == "Snooze (30 min)")
ns, state = setup()
state.items = {
	{ bagID = 0, slot = 1, itemID = 1, stackCount = 8 },
	{ bagID = 0, slot = 2, itemID = 1, stackCount = 12 },
	{ bagID = 0, slot = 3, itemID = 2, stackCount = 4 },
	{ bagID = 0, slot = 4, itemID = 3, stackCount = 99 },
	{ bagID = -1, slot = 1, itemID = 1, stackCount = 99 },
}
state.itemTypes[3] = { 2, 1 }
local supply = ns.GetFoodSupply()
assert(supply.count == 24 and supply.seconds == 24 * 15 * 60)
assert(supply.complete and supply.isFallback)
local supplyReads = state.bagReads
assert(ns.GetFoodSupply() == supply and state.bagReads == supplyReads)
state.items[1].stackCount = 7
state:event("BAG_UPDATE_DELAYED")
assert(ns.GetFoodSupply().count == 23)
state.foodTooltips[2] = { lines = { { leftText = "Loading food" } } }
state:event("GET_ITEM_INFO_RECEIVED", 2)
supply = ns.GetFoodSupply()
assert(supply.count == 19 and not supply.complete)
state.empty = true
state:event("BAG_UPDATE_DELAYED")
supply = ns.GetFoodSupply()
assert(supply.count == 0 and supply.seconds == 0 and supply.complete)
for rank = 0, 3 do
	ns, state = setup({ mockTraits = true, mockGourmandRank = rank })
	supply = ns.GetFoodSupply()
	assert(supply.gourmandRank == rank and not supply.isFallback)
	assert(supply.perServingSeconds == (15 + rank * 5) * 60)
	local estimateText = ns.GetFoodSupplyText()
	assert(estimateText:find(string.format("about %dm", 15 + rank * 5), 1, true))
	local traitReads = state.traitReads
	assert(ns.GetFoodSupply() == supply and state.traitReads == traitReads)
	state.gourmandRank = (rank + 1) % 4
	state:event("TRAIT_CONFIG_UPDATED", 101)
	supply = ns.GetFoodSupply()
	assert(supply.gourmandRank == state.gourmandRank and state.traitReads == traitReads + 1)
	state.gourmandRank = nil
	state:event("TRAIT_CONFIG_UPDATED", 101)
	supply = ns.GetFoodSupply()
	assert(supply.isFallback and supply.gourmandRank == nil and supply.perServingSeconds == 900)
end
ns, state = setup({ mockTraits = true, mockGourmandRank = 0 })
state.items[1].stackCount = 5
ns.Scan()
assert(ns.GetFoodSupplyText():find("about 1h 15m", 1, true))
state.items[1].stackCount = 8
state:event("BAG_UPDATE_DELAYED")
assert(ns.GetFoodSupplyText():find("about 2h", 1, true))
ns, state = setup({ mockTraits = true })
C_Traits.GetNodeInfo = function() error("Trait data unavailable") end
supply = ns.GetFoodSupply()
assert(supply.isFallback and supply.perServingSeconds == 900)
for _, iconMode in ipairs({ false, true }) do
	ns, state = setup({ screenIconMode = iconMode, screenDuration = 5,
		repeatReminders = false, mockTraits = true, mockGourmandRank = 2 })
	state.items[1].stackCount = 4
	ns.Scan()
	local frame = ns.alertFrame
	assert(frame.supplyText:GetText():find("4 servings, about 1h 40m", 1, true))
	assert(frame.supplyText:IsShown() ~= iconMode)
	if iconMode then
		frame.eatButton.scripts.OnEnter()
		assert(table.concat(GameTooltip.lines, " "):find("Gourmand Legacy talent: rank 2/3", 1, true))
		assert(table.concat(GameTooltip.lines, " "):find("Estimated: 25 min per food.", 1, true))
		assert(table.concat(GameTooltip.lines, " "):find("no active XP buff", 1, true))
	end
	local bagReads, traitReads = state.bagReads, state.traitReads
	for tick = 1, 60 do frame.scripts.OnUpdate(frame, 1 / 60) end
	for request = 1, 20 do ns.GetFoodSupplyText() end
	assert(state.bagReads == bagReads and state.traitReads == traitReads)
	local remaining = frame.remaining
	state.items[1].stackCount = 3
	state:event("BAG_UPDATE_DELAYED")
	assert(frame.supplyText:GetText():find("3 servings, about 1h 15m", 1, true))
	state.gourmandRank = 3
	state:event("TRAIT_CONFIG_UPDATED", 101)
	assert(frame.supplyText:GetText():find("3 servings, about 1h 30m", 1, true))
	assert(frame.remaining == remaining and state.chats == 1)
	state.items[2] = { bagID = 0, slot = 2, itemID = 2, stackCount = 2 }
	state.foodTooltips[2] = { lines = { { leftText = "Loading food" } } }
	state:event("BAG_UPDATE_DELAYED")
	assert(frame.supplyText:GetText():find("Known food supply:", 1, true))
	assert(not ns.GetFoodSupply().complete)
	state.foodTooltips[2] = { lines = {
		{ leftText = "Loaded food" }, { leftText = "Increases experience from kills by 5%" },
	} }
	state:event("GET_ITEM_INFO_RECEIVED", 2)
	state:runTimers()
	assert(frame.supplyText:GetText():find("5 servings, about 2h 30m", 1, true))
	ns.optionsPanel:Show()
	ns.RefreshFoodSupplyDisplay()
	assert(ns.optionsPanel.supplyText:GetText():find("Gourmand Legacy talent: rank 3/3\nEstimated: 30 min per food.", 1, true))
	ns.ShowScreenAlert("Preview", true)
	assert(not frame.supplyText:IsShown())
	if iconMode then
		frame.eatButton.scripts.OnEnter()
		assert(not table.concat(GameTooltip.lines, " "):find("Food supply:", 1, true))
	end
end
ns, state = setup({ screenIconMode = true, screenDuration = 5 })
state.auras = {
	{ spellId = 50, name = "Well Fed", expirationTime = state.now + 8 * 60 },
}
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Increases experience from kills by 3%" },
} }
ns.Scan()
local comparisonReads = state.bagReads
local auraComparisonReads = state.buffReads
local unitAuraReads = state.auraReads
ns.alertFrame.eatButton.scripts.OnEnter()
assert(table.concat(GameTooltip.lines, " "):find("XP food: 5%; active XP buff: 3% (8m left).", 1, true))
assert(state.bagReads == comparisonReads + 1 and state.buffReads == auraComparisonReads and state.auraReads == unitAuraReads)
ns.alertFrame.eatButton.scripts.OnEnter()
assert(state.bagReads == comparisonReads + 1 and state.buffReads == auraComparisonReads and state.auraReads == unitAuraReads)
state.auras[1].expirationTime = state.now + 2 * 60
state.buffTooltips[1] = { lines = {
	{ leftText = "Well Fed" }, { leftText = "Increases experience from kills by 2%" },
} }
state:event("UNIT_AURA", "player")
state:runTimers()
assert(table.concat(GameTooltip.lines, " "):find("XP food: 5%; active XP buff: 2% (2m left).", 1, true))
ns, state = setup()
state.partial = true
local loadingText = ns.GetFoodSupplyText()
assert(loadingText == ForeverSnackTrackL.foodSupplyLoading)
state.partial = false
state:event("BAG_UPDATE_DELAYED")
local fallbackText, fallbackRank, fallbackDuration = ns.GetFoodSupplyText()
assert(fallbackText:find("1 serving, about 15m", 1, true))
assert(fallbackRank == "Gourmand Legacy talent: rank unknown")
assert(fallbackDuration == "Estimate: 15 min per food.")
local carriedSeconds = ns.GetFoodSupply().seconds
state.buff = "Increases experience from kills by 5%"
state.auraExpirationTime = state.now + 300
state:event("UNIT_AURA", "player")
state:runTimers()
assert(ns.GetFoodSupply().seconds == carriedSeconds)
print("PASS: addon alert state, food actions, finite expiry, suppression, scaled positioning, classification, tooltip retries and food supply")