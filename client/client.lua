local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()
local PlayerJob = QBCore.Functions.GetPlayerData().job
local PlayerGang = QBCore.Functions.GetPlayerData().gang
local Counter = {}
local Targets = {}
local counting = {}
local counted = {}
local stacked = {}

--------------------------
--      Functions       --
--------------------------
--Used for debugging tables
local function printTable(tbl, initial)
  if initial then print('--[ '..initial..' ]--') end
  for key, value in pairs(tbl) do
    if type(value) == "table" then
      print(key .. " (table):")
      printTable(value)
    else
      print(key .. ":", value)
    end
  end
end

local time = 1000
local function loadModel(model) if not HasModelLoaded(model) then
	if Config.Debug then print(string.format(Lang:t('debug.loadModel'), model)) end
	while not HasModelLoaded(model) do
		if time > 0 then time = time - 1 RequestModel(model)
		else loadTime = 1000 print(string.format(Lang:t('debug.modelTO'), model)) break
		end
		Wait(10)
	end
end end

local function createProp(data, freeze, synced)
  loadModel(data.prop)
  local prop = CreateObject(data.prop, data.coords.x, data.coords.y, data.coords.z, synced or 0, synced or 0, 0)
  SetEntityHeading(prop, data.coords.w)
  FreezeEntityPosition(prop, freeze or 0)
  if Config.Debug then print(string.format(Lang:t('debug.propCreated'), prop)) end
  return prop
end

local function formatNumber(num)
  return string.format("%d", num):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
end

local function isAllowed(location)
  local data = Config.Locations[location]
  if Config.Debug then printTable(data, 'isAllowed') end
  local PlayerTable
  if data.restrictType == 'job' or data.restrictType == 'gang' then
    PlayerTable = data.restrictType == 'job' and PlayerJob or PlayerGang
  end
  if type(data.restrictName) == 'table' then
    if table.type(data.restrictName) == 'hash' then
      for tableName, tableGrade in pairs(data.restrictName) do
        if data.restrictType == 'job' then
          if PlayerTable.name == tableName and PlayerTable.grade >= tableGrade then
            return true
          end
        elseif data.restrictType == 'gang' then
          if PlayerTable.name == tableName and PlayerTable.grade.level >= tableGrade then
            return true
          end
        end
      end
    else
      for restrictName, restrictThing in pairs(data.restrictName) do
        if type(restrictName) == 'number' then
          for _, tableName in ipairs(data.restrictName) do
            if PlayerTable.name == tableName then
              return true
            end
          end
        elseif type(restrictName) == 'string' then
          if PlayerTable.name == restrictName then
            return true
          end
        end
      end
    end
  elseif type(data.restrictName) == 'string' then
    if PlayerTable.name == data.restrictName then
      return true
    end
  end
  return false
end

--------------------------
--       Threads        --
--------------------------
CreateThread(function()
  for location, data in pairs(Config.Locations) do
    if Config.Debug then printTable(data, location) end
    local x, y, z, w = table.unpack(data.coords)

    -- Create Counting Props
    if data.prop then
      local propModel = Config.Prop.model
      Counter[#Counter+1] = createProp({prop = propModel, coords = vector4(x, y, z, w)}, true, true)
      if Config.Debug then print(string.format(Lang:t('debug.propCreated2'), propModel, location, data.coords)) end
    end
    Targets[#Targets+1] = exports['qb-target']:AddCircleZone('Counter'..location, vector3(x, y, z), 0.35, {
      name = 'Counter '..location,
      debugPoly = Config.DebugPoly,
      useZ = true,
      }, {
      options = {
        { -- Step 1
          targeticon = Config.Prop.icon,
          label = string.format(Lang:t('label.counterTarget'), location)..'<br>'..Config.Prop.label,
          item = Config.Bills,
          canInteract = function()
            if not data.restricted then
              return true
            elseif data.restrictType == 'item' then
              return QBCore.Functions.HasItem(data.restrictName, 1)
            else
              return isAllowed(location)
            end
          end,
          action = function(entity)
            TriggerServerEvent('sg-moneycounter:server:checkAvailable', entity, location)
          end,
        },
        { -- Step 4
          targeticon = Config.Prop.icon,
          label = string.format(Lang:t('label.counterTarget'), location)..'<br>'..Config.Prop.label2,
          canInteract = function()
            if counting[location].inUse and counted[location].result and not stacked[location].result then
              return true
            end
          end,
          action = function()
            TriggerEvent('sg-moneycounter:client:countedBills', location) -- Step 5
          end,
        },
        { -- Step 7
          targeticon = Config.Prop.icon,
          label = string.format(Lang:t('label.counterTarget'), location)..'<br>'..Config.Prop.label3,
          canInteract = function()
            if stacked[location].result then
              return true
            end
          end,
          action = function()
            local data = counted[location].data
            counting[location] = { inUse = false }
            counted[location] = { result = false, data = nil }
            stacked[location] = { result = false }
            TriggerServerEvent('sg-moneycounter:server:stackBills', data) -- Step 8
          end,
        },
      },
    distance = 1.0,
    })
    Wait(500)
  end
end)

--------------------------
--        Events        --
--------------------------
-- Step 3
RegisterNetEvent('sg-moneycounter:client:countBills', function(data)
  if Config.Debug then printTable(data, 'countBills') end
  local ped = PlayerPedId()
  local coords = GetEntityCoords(data.entity, false)
  local location = data.counter
  TaskTurnPedToFaceCoord(ped, coords, 1500) Wait(500)
  QBCore.Functions.Notify(string.format(Lang:t('notify.loadingBills'), QBCore.Shared.Items[Config.Bills].label, location), 'primary', 3500)
	LocalPlayer.state:set("inv_busy", true, true)
  counting[location] = { inUse = true }
  QBCore.Functions.Progressbar('counting_money', Lang:t('progress.countLabel'), Config.CountTime * 1000, false, false, {
      disableMovement = true,
      disableCarMovement = true,
      disableMouse = false,
      disableCombat = true,
    }, {
      animDict = 'mp_cop_armoury', --'mp_common',
      anim = 'pistol_on_counter_cop', --'givetake1_a',
      flags = 16,
      task = nil,
    }, {}, {}, function() -- Done
      counted[location] = { result = true, data = data }
      ClearPedTasks(ped)
    end, function() -- Cancel
      TriggerServerEvent('sg-moneycounter:server:returnBills', data)
  end)
  LocalPlayer.state:set("inv_busy", false, true)
end)

-- Step 5
RegisterNetEvent('sg-moneycounter:client:countedBills', function(location)
  local data = counted[location].data
  if Config.Debug then printTable(data, 'countedBills') end
  QBCore.Functions.TriggerCallback('sg-moneycounter:server:getCount', function(counted)
    data.worth = tonumber(counted.worth)
    data.totalBags = tonumber(counted.bags)
    local countedBills = {}
    countedBills[#countedBills + 1] = {
      isMenuHeader = true,
      header = Lang:t('menu.mainHeader'),
      icon = 'fas fa-money-bill-wave'
    }
    countedBills[#countedBills + 1] = {
      header = string.format(Lang:t('menu.subHeader'), data.totalBags),
      txt = string.format(Lang:t('menu.subText'), formatNumber(data.worth), formatNumber(data.maxBagWorth)),
      icon = Config.PropIcon,
      params = {
        event = 'sg-moneycounter:client:stackBills', -- Step 6
        args = data,
      }
    }
    countedBills[#countedBills + 1] = {
      header = Lang:t('menu.close'),
      icon = 'fas fa-times-circle',
      params = {
        event = 'sg-moneycounter:client:cancelStack',
        args = data,
      }
    }
    exports['qb-menu']:openMenu(countedBills)
  end)
end)

RegisterNetEvent('sg-moneycounter:client:cancelStack', function(data)
  QBCore.Functions.Notify(string.format(Lang:t('notify.takingBills'), QBCore.Shared.Items[Config.Bills].label, data.counter), 'primary', 2500)
  counting[data.counter] = { inUse = false }
  counted[data.counter] = { result = false, data = nil }
  TriggerEvent('qb-menu:client:closeMenu')
  TriggerServerEvent('sg-moneycounter:server:returnBills', data)
end)

--Step 6
RegisterNetEvent('sg-moneycounter:client:stackBills', function(data)
  if Config.Debug then printTable(data, 'stackBills') end
  local coords = GetEntityCoords(data.entity, false)
  TaskTurnPedToFaceCoord(ped, coords, 1500)
  QBCore.Functions.Progressbar('stacking_money', Lang:t('progress.stackLabel'), Config.StackTime * 1000, false, false, {
    disableMovement = true,
    disableCarMovement = true,
    disableMouse = false,
    disableCombat = true,
  }, {
    animDict = 'amb@world_human_stand_impatient@male@no_sign@idle_a', --'watch@looking_at',
    anim = 'idle_a', --'base',
    flags = 1,
    task = nil,
  }, {}, {}, function() -- Done
    QBCore.Functions.Notify(string.format(Lang:t('notify.stackedBills'), QBCore.Shared.Items[Config.Bills].label, data.counter), 'primary', 3500)
    stacked[data.counter] = { result = true }
    ClearPedTasks(PlayerPedId())
    end, function() -- Cancel
  end)
end)

--------------------------
--     Core Events      --
--     DO NOT TOUCH     --
--------------------------
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
  PlayerData = QBCore.Functions.GetPlayerData()
  PlayerJob = QBCore.Functions.GetPlayerData().job
  PlayerGang = QBCore.Functions.GetPlayerData().gang
  for counter, data in pairs(Config.Locations) do
    counting[counter] = { inUse = false }
    counted[counter] = { result = false, data = nil }
    stacked[counter] = { result = false }
  end
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
  if Config.Debug then printTable(JobInfo, 'OnJobUpdate') end
  PlayerJob = JobInfo
end)

RegisterNetEvent('QBCore:Client:OnGangUpdate', function(GangInfo)
  if Config.Debug then printTable(GangInfo, 'OnGangUpdate') end
  PlayerGang = GangInfo
end)

AddEventHandler('onResourceStart', function(resource)
  if resource == GetCurrentResourceName() then
    PlayerData = QBCore.Functions.GetPlayerData()
    for counter, data in pairs(Config.Locations) do
      counting[counter] = { inUse = false }
      counted[counter] = { result = false, data = nil }
      stacked[counter] = { result = false }
    end
  end
end)

AddEventHandler('onResourceStop', function(resource)
	if resource == GetCurrentResourceName() then
    for k in pairs(Targets) do exports['qb-target']:RemoveZone(k) end
    for i = 1, #Counter do if DoesEntityExist(Counter[i]) then DeleteEntity(Counter[i]) end end
	end
end)