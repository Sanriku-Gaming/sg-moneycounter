local QBCore = exports['qb-core']:GetCoreObject()

--------------------------
--      Variables       --
--------------------------
local command = Config.Commands
local webhook = Config.Webhooks
local counters = {}
local countData = {}

local secretKey = math.random(1111111111, 9999999999)
if Config.Debug then print(string.format(Lang:t('debug.secret'), secretKey)) end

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

-- Step 2.5
function countBills(counter)
  local src = source
  local Player = QBCore.Functions.GetPlayer(src)
  local cid = Player.PlayerData.citizenid
  local pName = '['..src..'] '..Player.PlayerData.charinfo.firstname..' '..Player.PlayerData.charinfo.lastname..' ('..cid..')'
  local tempItems = {}
  local totalWorth = 0
  local totalBags = 0
  Wait(500)
  for _, item in pairs(Player.PlayerData.items) do
    if item.name == Config.Bills then
      totalWorth = totalWorth + (item.info.worth * item.amount)
      totalBags = totalBags + item.amount
      tempItems[#tempItems+1] = {
        name = item.name,
        slot = item.slot,
        amount = item.amount,
        worth = item.info.worth,
      }
      if Player.Functions.RemoveItem(item.name, item.amount, item.slot) then
        --TriggerClientEvent('inventory:client:ItemBox', id, QBCore.Shared.Items[item.name], 'remove', item.amount)
      end
      Wait(500)
    end
  end

  countData[cid] = {
    id = src,
    counter = counter,
    worth = totalWorth,
    bags = totalBags,
    items = tempItems
  }

  if webhook.enable then
    webhookData = {
      items = tempItems,
      totalBags = totalBags,
      totalWorth = totalWorth,
      counter = counter,
      pName = pName,
    }
    sendWebhook('countBills', webhookData)
	end

  if Config.Debug then printTable(countData[cid], 'countBills') end
end

function returnBills(data, target)
  local src = target and target or source
  local Player = QBCore.Functions.GetPlayer(src)
  if not Player then
    print(string.format(Lang:t('debug.notFound'), id))
    return
  end
  local cid = Player.PlayerData.citizenid
  local pName = '['..src..'] '..Player.PlayerData.charinfo.firstname..' '..Player.PlayerData.charinfo.lastname..' ('..cid..')'
  local tempItems = countData[cid].items
  if data.key ~= secretKey then
    local external = GetInvokingResource() ~= nil and GetInvokingResource() or 'UNKNOWN'
    print('^3[WARNING]:^7 Attempted exploit abuse of returnBills event.\nInvoking Resource: '..external..' - Source: '..src..' - Player: '..pName)
    return
  end
  if Config.Debug then printTable(tempItems, 'returnBills') end

  for _, item in pairs(tempItems) do
    local info = {}
    info.worth = item.worth
    if Player.Functions.AddItem(item.name, item.amount, item.slot, info) then
      TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item.name], 'add', item.amount)
    end
    Wait(500)
  end
  if webhook.enable then
    local webhookData = {
      items = tempItems,
      totalBags = totalBags,
      totalWorth = totalWorth,
      counter = countData[cid].counter,
      pName = pName,
    }
    sendWebhook('returnBills', webhookData)
	end
  if not data.dropped then
    counters[data.counter].inUse = false
  end
  countData[cid] = {}
end

function giveStackedBills(totalWorth, maxBagWorth, target)
  local src = target and target or source
  local Player = QBCore.Functions.GetPlayer(src)
  local numBags = math.floor(totalWorth / maxBagWorth)
  local remainder = totalWorth - (numBags * maxBagWorth)

  if not Player then
    print(string.format(Lang:t('debug.notFound'), src))
    return
  end

  if Config.StackBags and numBags > 0 then
    local info = {worth = maxBagWorth}
    if Player.Functions.AddItem(Config.Bills, numBags, false, info) then
      TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Bills], 'add', numBags)
    end
  elseif numBags > 0 then
    for i=1, numBags do
      local info = {worth = maxBagWorth}
      if Player.Functions.AddItem(Config.Bills, 1, false, info) then
        TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Bills], 'add', 1)
      end
      Wait(200)
    end
  end

  Wait(200)
  if remainder > 0 then
    local info = {worth = remainder}
    if Player.Functions.AddItem(Config.Bills, 1, false, info) then
      TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Bills], 'add', 1)
    end
  end
end

--------------------------
--      Callbacks       --
--------------------------
QBCore.Functions.CreateCallback('sg-moneycounter:server:getCount', function(source, cb)
  local Player = QBCore.Functions.GetPlayer(source)
  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  end
  local cid = Player.PlayerData.citizenid
  local worth, bags = countData[cid].worth, countData[cid].bags
  cb({worth = worth, bags = bags})
end)

--------------------------
--      Commands        --
--------------------------
QBCore.Commands.Add(command.resetName, Lang:t('command.resetText'), {{name = 'counter', help = Lang:t('command.resetHelpText')}}, true, function(source, args)
  local src = source
  local Player = QBCore.Functions.GetPlayer(src)
  local pName = '['..src..'] '..Player.PlayerData.charinfo.firstname..' '..Player.PlayerData.charinfo.lastname..' ('..Player.PlayerData.citizenid..')'
  local counter = args[1]
  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  end
  if counters[counter] then
    counters[counter].inUse = false
    TriggerClientEvent('QBCore:Notify', src, string.format(Lang:t('notify.counterReset'), counter), 'success')
    if webhook.enable then
      webhookData = {
        counter = counter,
        pName = pName,
      }
      sendWebhook(command.resetName, webhookData)
    end
  else
    TriggerClientEvent('QBCore:Notify', src, string.format(Lang:t('notify.counterMissing'), counter), 'error')
  end
end, command.resetPerm)

QBCore.Commands.Add(command.giveName, Lang:t('command.giveText'), { { name = 'total', help = Lang:t('command.giveHelpText1') }, { name = 'maxBagWorth', help = Lang:t('command.giveHelpText2') }, { name = 'targetId', help = Lang:t('command.giveHelpText3') } }, false, function(source, args)
  local src = source
  local targetID = args[3] ~= nil and tonumber(args[3]) or src
  local Player = QBCore.Functions.GetPlayer(src)
  local Target = QBCore.Functions.GetPlayer(targetID)

  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  elseif not Target then
    print(string.format(Lang:t('debug.notFound'), targetID))
    return
  end

  local pName = '['..src..'] '..Player.PlayerData.charinfo.firstname..' '..Player.PlayerData.charinfo.lastname..' ('..Player.PlayerData.citizenid..')'
  local tName = '['..targetID..'] '..Target.PlayerData.charinfo.firstname..' '..Target.PlayerData.charinfo.lastname..' ('..Target.PlayerData.citizenid..')'
  local worth = tonumber(args[1])
  local maxBagWorth = args[2] ~= nil and tonumber(args[2]) or worth

  if worth and maxBagWorth then
    giveStackedBills(worth, maxBagWorth, targetID)
    if webhook.enable then
      local numBags = math.floor(worth / maxBagWorth)
      local remainder = worth % maxBagWorth
      local totalBags = remainder > 0 and numBags + 1 or numBags
      local webhookData = {
        pName = pName,
        tName = tName,
        totalBags = totalBags,
        totalWorth = worth,
      }
      sendWebhook(command.giveName, webhookData)
    end
  else
    -- error validation
    local value = ''
    if not worth then
      value = value..Lang:t('command.giveHelpText1')..' (arg 1)'
    end
    if not maxBagWorth then
      if value ~= nil then value = value..', ' end
      value = value..Lang:t('command.giveHelpText2')..' (arg 2)'
    end
    TriggerClientEvent('QBCore:Notify', source, string.format(Lang:t('notify.missingVal'), value), 'error', 10000)
  end
end, command.givePerm)

if Config.Debug then
  -- for testing only
  QBCore.Commands.Add('randomMarked', '(Admin Only) Give Random Marked Bills', {}, true, function(source, args)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local randCount = math.random(2, 6)
    local info = {}
    for i = 1, randCount do
      local randBags = math.random(1, 5)
      local randWorth = math.random(5000, 9999)
      info.worth = tonumber(randWorth)
      Player.Functions.AddItem(Config.Bills, randBags, false, info)
      TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Bills], 'add', randBags)
    end
  end, 'god')
end

--------------------------
--       Events         --
--------------------------
-- Step 2
RegisterNetEvent('sg-moneycounter:server:checkAvailable', function(entity, counter)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
  if Config.Debug then print(src, entity, counter) end
  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  end
  if not counters[counter].inUse then
    counters[counter].inUse = true
    local data = {
      entity = entity,
      counter = counter,
      maxBagWorth = Config.Locations[counter].maxBagWorth,
      key = secretKey,
    }
    TriggerClientEvent('sg-moneycounter:client:countBills', src, data) -- Step 3
    countBills(counter)
  else
    TriggerClientEvent('QBCore:Notify', src, Lang:t('notify.inUse'), 'error', 5000)
  end
end)

-- Step 8
RegisterNetEvent('sg-moneycounter:server:stackBills', function(data)
  if Config.Debug then printTable(data, 'stackBills') end
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
  local cid = Player.PlayerData.citizenid
  local pName = '['..src..'] '..Player.PlayerData.charinfo.firstname..' '..Player.PlayerData.charinfo.lastname..' ('..Player.PlayerData.citizenid..')'
  local countedItems = countData[cid].items
	local info = {}
	local worth = countData[cid].worth
	local totalBags = countData[cid].bags

  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  end
  if data.key ~= secretKey then
    local external = GetInvokingResource()
    print('^3[WARNING]:^7 Attempted exploit abuse of stackBills event.\nInvoking Resource: '..external..' - Source: '..src..' - Player: '..pName)
    return
  end

  giveStackedBills(worth, data.maxBagWorth)
  if webhook.enable then
    local webhookData = {
      items = countedItems,
      totalBags = totalBags,
      totalWorth = worth,
      counter = data.counter,
      pName = pName,
    }
    sendWebhook('stackBills', webhookData)
  end
  counters[data.counter].inUse = false
  countData[cid] = {}
end)

RegisterNetEvent('sg-moneycounter:server:returnBills', function(data)
  local Player = QBCore.Functions.GetPlayer(source)
  if not Player then
    print(string.format(Lang:t('debug.notFound'), source))
    return
  end
  returnBills(data)
end)

--------------------------
--     Core Events      --
--     DO NOT TOUCH     --
--------------------------
AddEventHandler('playerDropped', function()
  local src = source
  local Player = QBCore.Functions.GetPlayer(src)
  if not Player then
    if Config.Debug then print(string.format(Lang:t('debug.notFound'), source)) end
    return
  end
  local cid = Player.PlayerData.citizenid
  if countData[cid] and countData[cid].items ~= nil then
    local counter = countData[cid].counter
    counters[counter].inUse = false
    if Config.Debug then print(string.format(Lang:t('debug.dropped'), src, counter)) end
  end
end)

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
  local src = source
  local Player = QBCore.Functions.GetPlayer(src)
  local cid = Player.PlayerData.citizenid
  Wait(500)
  if not Player then
    if Config.Debug then print(string.format(Lang:t('debug.notFound'), src)) end
    return
  end
  if countData[cid] and countData[cid].items ~= nil then
    local data = {
      key = secretKey,
      dropped = true,
    }
    returnBills(data, src)
  end
end)

AddEventHandler('onResourceStart', function(resource)
  if resource == GetCurrentResourceName() then
    if GetCurrentResourceName() ~= 'sg-moneycounter' then
      print('^1[ERROR]:^0 ^3RESOURCE NAME CHANGED^0')
    else
      for counter, data in pairs(Config.Locations) do
        counters[counter] = { inUse = false }
      end
    end
    if Config.Webhooks.enable and Config.Webhooks.url == '' then
      print('^1---------------------------------------------------------------------^0')
      print('^1[ERROR]:^0 ^3Config.Webhooks.url^0 is blank. Please configure your webhook.')
      print('^1---------------------------------------------------------------------^0')
      Config.Webhooks.enable = false
    end
  end
end)