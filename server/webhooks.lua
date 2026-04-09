local QBCore = exports['qb-core']:GetCoreObject()
--------------------------
--      Variables       --
--------------------------
local webhookQueue = {}

local colors = { -- https://www.spycolor.com/
    ['default'] = 14423100,
    ['blue'] = 255,
    ['red'] = 16711680,
    ['green'] = 65280,
    ['white'] = 16777215,
    ['black'] = 0,
    ['orange'] = 16744192,
    ['yellow'] = 16776960,
    ['pink'] = 16761035,
    ['lightgreen'] = 65309,
}

--------------------------
--      Functions       --
--------------------------
function sendWebhook(webhookType, webhookData)
  local table = Config.Webhooks[webhookType]
  local tagEveryone = table.tagEveryone or false
  -- Build webhookMessage
  local postData = {}
  local webhookMessage = ''
  local description
  if webhookData.items then
    for _, item in ipairs(webhookData.items) do
      webhookMessage = webhookMessage .. string.format(Lang:t('webhook.main'), item.slot, item.name, item.amount, item.worth) .. '\n'
    end
  end
  -- Build webhook description
  if webhookType == 'countBills' then
    description = string.format(Lang:t('webhook.countBills'), webhookData.pName, webhookData.counter, webhookMessage)
  elseif webhookType == 'stackBills' then
    description = string.format(Lang:t('webhook.stackBills'), webhookData.pName, webhookData.counter, webhookData.totalBags, webhookData.totalWorth)
  elseif webhookType == 'returnBills' then
    description = string.format(Lang:t('webhook.returnBills'), webhookData.pName, webhookData.counter, webhookMessage)
  elseif webhookType == Config.Commands.resetName then
    description = string.format(Lang:t('webhook.resetCommand'), webhookData.pName, webhookData.counter)
  elseif webhookType == Config.Commands.giveName then
    description = string.format(Lang:t('webhook.giveCommand'), webhookData.pName, webhookData.tName, webhookData.totalBags, webhookData.totalWorth)
  end

  -- Build embed data for webhook
  local embedData = {
    {
      ['author'] = {
        ['name'] = 'SG Logs',
        ['icon_url'] = Config.Webhooks.icon,
      },
      ['title'] = table.label,
      ['color'] = colors[table.color] or colors['default'],
      ['description'] = description,
      ['footer'] = {
        ['text'] = os.date('%c'),
      },
    }
  }

  if not webhookQueue[webhookType] then webhookQueue[webhookType] = {} end
  webhookQueue[webhookType][#webhookQueue[webhookType] + 1] = { data = embedData }

  if #webhookQueue[webhookType] >= 10 then
    if tagEveryone then
      postData = {username = 'SG Logs', content = '@everyone', embeds = {}}
    else
      postData = {username = 'SG Logs', embeds = {}}
    end
    postData = {username = 'SG Logs', embeds = {}}
    for i = 1, #webhookQueue[webhookType] do postData.embeds[#postData.embeds + 1] = webhookQueue[webhookType][i].data[1] end
    PerformHttpRequest(Config.Webhooks.url, function() end, 'POST', json.encode(postData), { ['Content-Type'] = 'application/json' })
    webhookQueue[webhookType] = {}
  end
end

CreateThread(function()
  local timer = 0
  while true do
    Wait(1000)
    timer = timer + 1
    if timer >= 30 then -- If 30 seconds have passed, post the logs
      timer = 0
      for name, queue in pairs(webhookQueue) do
        if #queue > 0 then
          local postData = {username = 'SG Logs', embeds = {}}
          if Config.Webhooks[name].tagEveryone then
            postData = {username = 'SG Logs', content = '@everyone', embeds = {}}
          end
          for i = 1, #queue do
            postData.embeds[#postData.embeds + 1] = queue[i].data[1]
          end
          PerformHttpRequest(Config.Webhooks.url, function() end, 'POST', json.encode(postData), {['Content-Type'] = 'application/json'})
          webhookQueue[name] = {}
        end
      end
    end
  end
end)