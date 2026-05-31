local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Setup Variables
local Player = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local state = require(Player.PlayerScripts.modules.state.producer)
local brainrotUT = require(ReplicatedStorage.shared.utils.brainrotUT)

-- Blacklist setup (Lokasi yang diabaikan oleh Auto Farm V2)
local FarmBlacklist = {
    Vector3.new(713.568, 34.479, -938.327),
    Vector3.new(404.690, 34.479, 370.013),
    Vector3.new(505.873, 34.479, 64.265)
}
local BLACKLIST_RADIUS = 10

local TARGET_DEST = CFrame.new(-40.775, 34.056, -296.381) * CFrame.Angles(0.000, 1.321, -0.000)
local RETURN_CFRAME = CFrame.new(-58.607, 33.357, -299.750) * CFrame.Angles(0, math.rad(-46.18), 0)
local baseList = {"noob", "brainrot67", "esokSekolah", "karkarKurkurkur", "yellowLuckyBlock", "strewberry", "jobJobJobSahur", "frogioBlingo", "dragonCannelloni", "lavaGolem", "eleccoBee", "meowl"}
local coilList = {"dreamcoil", "abysscoil", "infernocoil", "watercoil", "poisoncoil", "yellowcoil", "rainbowcoil", "bluecoil", "redcoil", "lavacoil", "magmacoil", "honeycoil", "shinycoil"}
local variantList = {"normal", "gold", "diamond", "astral", "blazing", "honey", "poison"}
local Whitelist = {"brainrot21", "brainrot67", "brainrot69", "glacierello", "galactioFantasma", "grappellinoDoro", "martinoGravitino", "potatoRider", "rubichettoCubini", "strawberryElephant", "cupitronUFO", "dindinvaullero", "techScorpio", "techDimon", "tralaleroTralala", "trippiTroppi", "tungTungTungSahur", "wOrL", "rubickPlanet", "strawberelliFlamingelli", "talpaDiFerro", "pipiKiwi", "porkupine", "penguinoCocosino", "penguinoPhone", "pepperoniPenguino", "pipiAvocado", "pipiCorni", "laCasaBoo", "liriliLarila", "meowl", "trubobuzzoFrazzolopoulos", "grappeminoDojo", "spookyCombinasion", "dragonCannelloni", "headlessHorse", "foxitaAnanasita", "cactoHipopotamo", "cappuccinoAssassino", "chimpanziniBananini", "blueberriniOctopusini", "bombardinoCrocodilo", "bonecaAmbalabu", "brrBrrPatapim", "bananitaDolphinita", "banditoBobritto", "blueElephant", "avocadiniGuffo", "ballerinaCappuccina", "bambiniCrostini", "crostinaGelifio", "los67", "brainrot76", "Dugdug", "fireCappuccino", "fireMedusa", "fireDragon", "pinkMedussi", "sadoSkeletono", "udinDinDun", "frogzoSoda", "stoupoTraffico", "eleccoBee", "vulture", "tralalaTralalita", "sadoBananito", "pineaplino", "tractoDino", "rengRongo", "neonMeowl", "crocoBling", "jobJobDiablo", "lordoRobo", "kingFalken"}

_G.IsActive, _G.IsActiveV2, _G.AutoCollect, _G.FreezeGuard, _G.SpeedBoost, _G.AutoFusion, _G.AntiAFK = false, false, false, false, false, false, true
local speedValue = 45
local isFarmingV2 = false
local selectedBase = baseList[1]
local selectedWhitelist, SelectedVariants = {}, {}
local brainrotObjects, selectedBrainrots, SelectedRarityUpgrade, RarityToPlace = {}, {}, {}, {}
local TargetLevel, SellToggle, RarityToSell = 10, false, {}

local function isFarmBlacklisted(pos)
    for _, blackPos in pairs(FarmBlacklist) do
        if (pos - blackPos).Magnitude < BLACKLIST_RADIUS then return true end
    end
    return false
end

local function enterSelectedNest()
    local remote = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container
    pcall(function() remote["game.nest.leaveNest"]:FireServer(); task.wait(0.5); remote["game.nest.enterNest"]:FireServer(selectedBase) end)
end

local function startFarmingV2(model)
    pcall(function()
        local remotes = require(ReplicatedStorage.shared.remotes)
        local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local targetPos = model:GetPivot().Position
        local closestNest = nil
        local minDistance = 200
        for _, n in ipairs(CollectionService:GetTagged("NestTeleport")) do
            local dist = (n.Position - targetPos).Magnitude
            if dist < minDistance then closestNest = n; minDistance = dist end
        end
        if not closestNest then return end
        for i = 1, 3 do remotes.game.nest.enterNest:fire(closestNest:GetAttribute("name")); task.wait(0.1) end
        task.wait(1.0)
        local tween = TweenService:Create(hrp, TweenInfo.new((hrp.Position - targetPos).Magnitude / 38, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
        tween:Play(); tween.Completed:Wait()
        local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then prompt:InputHoldBegin(); task.wait(prompt.HoldDuration + 0.2); prompt:InputHoldEnd() end
        remotes.game.nest.leaveNest:fire()
        task.wait(0.5)
        local returnTween = TweenService:Create(hrp, TweenInfo.new((hrp.Position - RETURN_CFRAME.Position).Magnitude / 38, Enum.EasingStyle.Linear), {CFrame = RETURN_CFRAME})
        returnTween:Play(); returnTween.Completed:Wait()
    end)
end

-- UI
local Window = Rayfield:CreateWindow({Name = "Pumba Hub V3.9 Final Full", LoadingTitle = "Loading...", ConfigurationSaving = {Enabled = true, FileName = "PumbaConfig"}})
local FarmTab, MiscTab, UtilityTab, FusionTab, ServerTab = Window:CreateTab("Farm"), Window:CreateTab("Misc"), Window:CreateTab("Utility"), Window:CreateTab("Fusion"), Window:CreateTab("Server")

-- TAB FARM
FarmTab:CreateSection("Farm V1"); FarmTab:CreateToggle({Name = "Auto Farm V1", Callback = function(v) _G.IsActive = v if v and selectedBase then enterSelectedNest() end end})
FarmTab:CreateDropdown({Name = "Pilih Base", Options = baseList, Callback = function(o) selectedBase = o[1] end})
FarmTab:CreateSection("Farm V2"); FarmTab:CreateToggle({Name = "Auto Farm V2", Callback = function(v) _G.IsActiveV2 = v end})
FarmTab:CreateDropdown({Name = "Pilih Whitelist", Options = Whitelist, MultipleOptions = true, Callback = function(v) selectedWhitelist = v end})
FarmTab:CreateDropdown({Name = "Pilih Variant", Options = variantList, MultipleOptions = true, Callback = function(o) SelectedVariants = {} for _, v in pairs(o) do SelectedVariants[v] = true end end})
FarmTab:CreateSection("Movement"); FarmTab:CreateToggle({Name = "Speed Boost", Callback = function(v) _G.SpeedBoost = v end})
FarmTab:CreateToggle({Name = "Freeze Guard", Callback = function(v) _G.FreezeGuard = v end})

-- TAB MISC
MiscTab:CreateToggle({Name = "Auto Collect", Callback = function(v) _G.AutoCollect = v if v then task.spawn(function() while _G.AutoCollect and task.wait(1) do local r = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.base.collectPadMoney"] for i = 1, 40 do pcall(function() r:InvokeServer(i) end) end end end) end end})
MiscTab:CreateDropdown({Name = "Buy Base", Options = baseList, Callback = function(o) pcall(function() ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.nests.buyNest"]:FireServer(o[1]) end) end})
MiscTab:CreateDropdown({Name = "Buy Coil", Options = coilList, Callback = function(o) pcall(function() ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.toolShop.buySpeedCoil"]:FireServer(o[1]:gsub("coil","")) end) end})
MiscTab:CreateButton({Name = "Sell All Items", Callback = function() pcall(function() ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.backpack.sellAllItems"]:FireServer("brainrot") end) end})
MiscTab:CreateSection("Auto Sell by Rarity")
local RarityDropdown = MiscTab:CreateDropdown({Name = "Pilih Rarity untuk Dijual", Options = {}, MultipleOptions = true, Callback = function(o) RarityToSell = {} for _, v in pairs(o) do RarityToSell[v] = true end end})
MiscTab:CreateToggle({Name = "Auto Sell Enabled", Callback = function(v) SellToggle = v end})

-- TAB UTILITY
UtilityTab:CreateSection("Auto Upgrade"); UtilityTab:CreateInput({Name = "Target Level", PlaceholderText = "10", Callback = function(t) TargetLevel = tonumber(t) or 10 end})
local UpgradeDropdown = UtilityTab:CreateDropdown({Name = "Pilih Brainrot (Spesifik)", Options = {}, MultipleOptions = true, Callback = function(o) selectedBrainrots = {} for _, d in pairs(o) do for _, obj in pairs(brainrotObjects) do if d == ("["..obj.slot.."] "..obj.name.." | Lvl: "..tostring(obj.level or 1).." | "..tostring(obj.variant or "None")) then table.insert(selectedBrainrots, obj) end end end end})
UtilityTab:CreateButton({Name = "Select All Brainrots", Callback = function() local names = {} for _, obj in pairs(brainrotObjects) do table.insert(names, "["..obj.slot.."] "..obj.name.." | Lvl: "..tostring(obj.level or 1).." | "..tostring(obj.variant or "None")) end UpgradeDropdown:Set(names) end})
UtilityTab:CreateButton({Name = "Deselect All", Callback = function() selectedBrainrots = {}; UpgradeDropdown:Set({}) end})
local RarityDropdown2 = UtilityTab:CreateDropdown({Name = "Pilih Rarity untuk Upgrade", Options = {}, MultipleOptions = true, Callback = function(o) SelectedRarityUpgrade = {} for _, v in pairs(o) do SelectedRarityUpgrade[v] = true end end})
UtilityTab:CreateButton({Name = "Start Auto Upgrade", Callback = function() local remote = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.base.levelUpBrainrot"] local currentBase = state:getState().store.data[Player.Name].base.brainrots if #selectedBrainrots > 0 then for _, br in pairs(selectedBrainrots) do local liveBr = currentBase[br.slot] if liveBr and (liveBr.level or 1) < TargetLevel then for i = 1, (TargetLevel - (liveBr.level or 1)) do remote:FireServer(liveBr.id) task.wait(0.08) end end end else for slot, br in pairs(currentBase) do local objData = brainrotUT.getBrainrot(br.name, br.variant) if objData and objData.getRarity then local r = objData:getRarity() local rName = (typeof(r) == "table" and (r._name or r.name)) or tostring(r) if SelectedRarityUpgrade[rName] and (br.level or 1) < TargetLevel then for i = 1, (TargetLevel - (br.level or 1)) do remote:FireServer(br.id) task.wait(0.08) end end end end end end})
UtilityTab:CreateSection("Auto Place / Unplace")
local PlaceRarityDropdown = UtilityTab:CreateDropdown({Name = "Pilih Rarity untuk di-Place", Options = {}, MultipleOptions = true, Callback = function(o) RarityToPlace = {} for _, v in pairs(o) do RarityToPlace[v] = true end end})
UtilityTab:CreateButton({Name = "Place Selected Rarity", Callback = function() local remote = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.base.placeBrainrot"] local data = state:getState().store.data[Player.Name] local items = data and data.backpack and data.backpack.items or {} local base = data.base.brainrots or {} local usedSlots = {} for slot, _ in pairs(base) do usedSlots[tonumber(slot)] = true end local currentSlot = 1 for _, item in pairs(items) do if item.type == "brainrot" and item.brainrot then local b = item.brainrot local obj = brainrotUT.getBrainrot(b.name, b.variant) if obj and obj.getRarity then local r = obj:getRarity() local rName = (typeof(r) == "table" and (r._name or r.name)) or tostring(r) if RarityToPlace[rName] then while usedSlots[currentSlot] do currentSlot = currentSlot + 1 end if currentSlot <= 46 then remote:FireServer(b.id, currentSlot) usedSlots[currentSlot] = true task.wait(0.1) end end end end end end})
UtilityTab:CreateButton({Name = "Unplace All", Callback = function() local remote = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.base.unplaceBrainrot"] for i = 1, 46 do remote:FireServer(i) task.wait(0.05) end end})

-- TAB FUSION
FusionTab:CreateSection("Auto Fusion Tralalita (Sado, Cappuccino, Medusa)")
FusionTab:CreateToggle({Name = "Active Auto Fusion", Callback = function(v) _G.AutoFusion = v end})

-- TAB SERVER
ServerTab:CreateToggle({Name = "Anti AFK", CurrentValue = true, Callback = function(v) _G.AntiAFK = v end})
ServerTab:CreateButton({Name = "Hop Server", Callback = function() game:GetService("TeleportService"):Teleport(game.PlaceId, Player) end})

-- THREADS
task.spawn(function()
    local target = {"sadoBananito", "fireCappuccino", "fireMedusa"}
    while task.wait(3) do
        if _G.AutoFusion then
            local data = state:getState().store.data[Player.Name]
            local items = data and data.backpack and data.backpack.items or {}
            local has = {sadoBananito = false, fireCappuccino = false, fireMedusa = false}
            for _, item in pairs(items) do if item.type == "brainrot" and item.brainrot then has[item.brainrot.name] = true end end
            local missing = nil
            for _, n in pairs(target) do if not has[n] then missing = n; break end end
            if missing then
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj:GetAttribute("name") == missing and obj:FindFirstChildWhichIsA("ProximityPrompt", true) then
                        isFarmingV2 = true; startFarmingV2(obj); isFarmingV2 = false; break
                    end
                end
            else
                ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.fuse.createFuse"]:FireServer("tralala")
                task.wait(600)
            end
        end
    end
end)

-- THREAD AUTO FARM V2 (DENGAN BLACKLIST)
task.spawn(function() 
    while task.wait(0.5) do 
        if _G.IsActiveV2 and not isFarmingV2 then 
            for _, obj in pairs(workspace:GetDescendants()) do 
                if _G.IsActiveV2 and obj:IsA("Model") and obj:FindFirstChildWhichIsA("ProximityPrompt", true) then 
                    if not isFarmBlacklisted(obj:GetPivot().Position) then
                        local attrName = obj:GetAttribute("name")
                        local attrVariant = obj:GetAttribute("variant") or "normal"
                        local isWhitelisted = (#selectedWhitelist == 0 or table.find(selectedWhitelist, attrName))
                        local isVariantMatch = (next(SelectedVariants) == nil or SelectedVariants[attrVariant])
                        if isWhitelisted and isVariantMatch then 
                            isFarmingV2 = true; startFarmingV2(obj); isFarmingV2 = false; break 
                        end
                    end
                end 
            end 
        end 
    end 
end)

task.spawn(function() while task.wait(2) do if SellToggle then local data = state:getState().store.data[Player.Name] local items = data and data.backpack and data.backpack.items or {} local remote = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container["data.backpack.sellItem"] for _, item in pairs(items) do if item.type == "brainrot" and item.brainrot then local obj = brainrotUT.getBrainrot(item.brainrot.name, item.brainrot.variant) if obj and obj.getRarity then local r = obj:getRarity() local name = (typeof(r) == "table" and (r._name or r.name)) or tostring(r) if RarityToSell[name] then remote:FireServer(item.brainrot.id) task.wait(0.05) end end end end end end end)
task.spawn(function() while task.wait(3) do local data = state:getState().store.data[Player.Name] if data and data.base and data.base.brainrots then local base = data.base.brainrots brainrotObjects = {} local names = {} local rarities = {} local backpackRarities = {} for slot, br in pairs(base) do local obj = br obj.slot = slot table.insert(brainrotObjects, obj) table.insert(names, "["..slot.."] "..br.name.." | Lvl: "..tostring(br.level or 1).." | "..tostring(br.variant or "None")) local objData = brainrotUT.getBrainrot(br.name, br.variant) if objData and objData.getRarity then local r = objData:getRarity() local rName = (typeof(r) == "table" and (r._name or r.name)) or tostring(r) rarities[rName] = true end end local items = data.backpack and data.backpack.items or {} for _, item in pairs(items) do if item.type == "brainrot" and item.brainrot then local obj = brainrotUT.getBrainrot(item.brainrot.name, item.brainrot.variant) if obj and obj.getRarity then local r = obj:getRarity() local rName = (typeof(r) == "table" and (r._name or r.name)) or tostring(r) backpackRarities[rName] = true end end end if #names > 0 then UpgradeDropdown:Refresh(names, true) end local finalRarities = {} for k, _ in pairs(rarities) do table.insert(finalRarities, k) end RarityDropdown2:Refresh(finalRarities, true) local finalBackpackRarities = {} for k, _ in pairs(backpackRarities) do table.insert(finalBackpackRarities, k) end RarityDropdown:Refresh(finalBackpackRarities, true) PlaceRarityDropdown:Refresh(finalBackpackRarities, true) end end end)
task.spawn(function() RunService.RenderStepped:Connect(function(dt) if _G.SpeedBoost then local h = Player.Character and Player.Character:FindFirstChild("Humanoid") if h and h.MoveDirection.Magnitude > 0 then Player.Character.HumanoidRootPart.CFrame = Player.Character.HumanoidRootPart.CFrame + (h.MoveDirection * (speedValue * dt)) end end end) end)
task.spawn(function() while task.wait(0.1) do if _G.FreezeGuard then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Attachment") and o.Name == "SleepAttach" then local h = o.Parent.Parent:FindFirstChild("Humanoid") if h then if h.WalkSpeed ~= 0 then h.WalkSpeed = 0 end if h:FindFirstChild("Animator") then for _, t in pairs(h.Animator:GetPlayingAnimationTracks()) do t:Stop() end end end end end end end end)
ProximityPromptService.PromptTriggered:Connect(function(prompt, player) if player == Player and _G.IsActive and selectedBase then _G.IsActive = false; task.wait(0.35); local container = ReplicatedStorage.packages._Index["littensy_remo@1.5.3"].remo.container; pcall(function() container["game.nest.leaveNest"]:FireServer() end); repeat task.wait(0.1) until (Player.Character.HumanoidRootPart.Position - Vector3.new(0,0,0)).Magnitude > 0; local hrp = Player.Character.HumanoidRootPart; local hum = Player.Character.Humanoid; hum:ChangeState(Enum.HumanoidStateType.Freefall); local dist = (hrp.Position - TARGET_DEST.Position).Magnitude; local tween = TweenService:Create(hrp, TweenInfo.new(dist / 30, Enum.EasingStyle.Linear), {Position = TARGET_DEST.Position}); tween:Play(); tween.Completed:Wait(); hrp.CFrame = TARGET_DEST; hum:ChangeState(Enum.HumanoidStateType.GettingUp); task.wait(0.5); enterSelectedNest(); _G.IsActive = true end end)
