addonName, KLAddon = ... 		-- Global
local KLAddon = KLAddon	-- Local

--		TODO: 	Make a log/history that you can scroll through to see items?




-- local postCombatCheck
local EventHandlerFrame = CreateFrame("FRAME", "SSAFrame")
local MessageFrame = CreateFrame("MESSAGEFRAME", "SSAMessageFrame")

MessageFrame:SetPoint("CENTER", 0, 200)
MessageFrame:SetSize(800, 100)
MessageFrame:SetFontObject(GameFontNormal)
MessageFrame:Hide()

EventHandlerFrame:RegisterEvent("ENCOUNTER_LOOT_RECEIVED")
EventHandlerFrame:RegisterEvent("CHAT_MSG_LOOT")
-- EventHandlerFrame:RegisterEvent("PLAYER_REGEN_ENABLED")


EventHandlerFrame:SetScript("OnEvent", function(self, event, ...)

	if event == "ENCOUNTER_LOOT_RECEIVED" then
	
		if issecretvalue(...) then 
			postCombatCheck = { event, ... }
			return 
		end
		
		postCombatCheck = nil 
		
		local _, _, link, _, _, pname = ...
		
		local data = C_TooltipInfo.GetHyperlink(link) 	-- Snatch tooltip info of item
		if not data or pname ~= GetUnitName("player") then return end 			-- Not found, end
		
		local itemType = select(12, C_Item.GetItemInfo(link))
		if not itemType or itemType ~= "2" and itemType ~= "4" then return end 	-- We only want armor or weapons
		
		
		for _,line in pairs(data.lines) do 		-- Fetch tooltip text
		
			local text = line.leftText 			-- Left text has the info we care about
		
			if string.find(text, "Speed") then
		
				MessageFrame:SetTimeVisible(5)
				MessageFrame:AddMessage(link .. " - Speed found!", 1, 1, 1, 1)
				MessageFrame:Show()
				C_Timer.After(5, function()
					MessageFrame:Hide()
				end)
				PlaySoundFile("Interface\\AddOns\\RareScannerSounds\\botw-interact.ogg", "Master")
			end
        end
		
	elseif event == "CHAT_MSG_LOOT" then
		
		if issecretvalue(...) then 
			postCombatCheck = { event, ... }
			return 
		end
		
		postCombatCheck = nil
		
		local text = ...
		
		if not string.find(text, "You") then return end
		
		local _, lootMsg = string.find(text, ": ")
		
		if lootMsg then
		
			local link = string.sub(text, lootMsg)
			
			local itemType = select(12, C_Item.GetItemInfo(link))
			if not itemType or itemType ~= "2" and itemType ~= "4" then return end 	-- We only want armor or weapons
			
			local data = C_TooltipInfo.GetHyperlink(link) 	-- Snatch tooltip info of item
			
			if not data then return end 			-- Not found, end
			
			for _,line in pairs(data.lines) do 		-- Fetch tooltip text
			
				local text = line.leftText 			-- Left text has the info we care about
			
				if string.find(text, "Speed") then
				
					MessageFrame:SetTimeVisible(5)
					MessageFrame:AddMessage(link .. " - Speed found!", 1, 1, 1, 1)
					PlaySoundFile("Interface\\AddOns\\RareScannerSounds\\botw-interact.ogg", "Master")
					
				end
			end
		end
		
	elseif event == "PLAYER_REGEN_ENABLED" then
		
		if postCombatCheck then
			print("postCombatCheck fired:"..postCombatCheck[1].." | "..postCombatCheck[2])
			OnEvent(self, postCombatCheck[1], postCombatCheck[2])
		end
	end
end)

	