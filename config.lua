print('^2Money Counter^7 - Money Counter Script by ^4Nicky of SG Scripts^7')
------------------------
--       CONFIG       --
------------------------

Config = Config or {}

Config = {
  Debug = false,                                                            -- Set to true to add prints
  DebugPoly = false,                                                        -- Set to true to add polyzone debug

  Bills = 'markedbills',                                                    -- Item name for your markedbills (change if using a different item)

  CountTime = 15,                                                           -- Progressbar time in seconds to count bills
  StackTime = 10,                                                           -- Progressbar time in seconds to stack bills

  StackBags = true,                                                         -- Set true to add all full bags (maxBagWorth) to a single item stack, false for individual items
  -- Example:
  -- StackBags = false: $345123 will give 1 markedbills worth $100000 each 3 times, and 1 markedbills worth $45123  | 4 total slots in inventory
  -- StackBags = true : $345123 will give 3 markedbills worth $100000 each 1 time, and 1 markedbills worth $45123   | 2 total slots in inventory
}

Config.Commands = {
  resetName = 'resetCounter',                                               -- Command name (ex: /resetCounter)
  resetPerm = 'admin',                                                      -- Permission level for command (mod, admin, god)

  giveName = 'giveMarked',                                                  -- Command name (ex: /giveMarked)
  givePerm = 'god',                                                         -- Permission level for command (mod, admin, god)
}

Config.Webhooks = {
  enable = true,
  --url = 'https://discord.com/api/webhooks/1149201726881153074/5ZQtT3fLQVy3qJQ2yVltZR_Wn4yxR49YtI0vTeZ269hQ29Wbgmg_N4HyA2O_7fBMHbbo',
  url = '',
  icon = 'https://avatars.githubusercontent.com/u/100663906?v=4',

  countBills = {
    label = 'Count Bills',
    color = 'yellow',
    tagEveryone = false,
  },

  stackBills = {
    label = 'Stacked Bills',
    color = 'green',
    tagEveryone = false,
  },

  returnBills = {
    label = 'Return Bills',
    color = 'red',
    tagEveryone = false,
  },

---@param These should be the same as Config.Commands resetName and giveName
  resetCounter = {
    label = 'Reset Counter',
    color = 'white',
    tagEveryone = false,
  },

  giveMarked = {
    label = 'Give Marked Bills',
    color = 'black',
    tagEveryone = false,
  },
}

Config.Prop = {                                                             -- Prop Settings
  model = 'bkr_prop_money_counter',                                         -- Prop Model
  icon = 'fas fa-money-bill',                                               -- Icon for ThirdEye interaction
  label = 'Count Bills',                                                    -- Text for ThirdEye interaction (option 1)
  label2 = 'View Count Result',                                             -- Text for ThirdEye interaction (option 2)
  label3 = 'Grab Stacked Bills',                                            -- Text for ThirdEye interaction (option 3)
}

Config.Locations = {                                                        -- Locations of the Money Counting Prop
  ['1'] = {                                                                 -- Index (ensure numbers are in order)
    coords = vector4(-149.83, -645.43, 168.77, 95.91),                      -- Location of prop or interaction point
    prop = true,                                                            -- Set true to spawn a prop, false if a prop already exists
    maxBagWorth = 100000,                                                   -- Max worth per bag (stack of items)
    restricted = false,                                                     -- Set true to restrict use to a certain gang or job
    restrictType = '',                                                      -- (job | gang | item)
    restrictName = '',                                                      -- (jobname | gangname | itemname) (also accepts ranks {['gangname'] = rank})
  },
  ['2'] = {
    coords = vector4(-149.94, -644.38, 168.77, 98.49),
    prop = true,
    maxBagWorth = 250000,
    restricted = true,
    restrictType = 'job',
    restrictName = 'police',
    --[[ restrictName = {'police', 'bcso', 'sasp'}, ]]
  },
  ['3'] = {
    coords = vector4(-150.03, -643.24, 168.77, 95.91),
    prop = true,
    maxBagWorth = 250000,
    restricted = true,
    restrictType = 'gang',
    restrictName = {['lostmc'] = 3},
    --restrictName = {['lostmc'] = 3, ['thefamily'] = 2},
  },
  ['4'] = {
    coords = vector4(-150.17, -641.8, 168.77, 97.38),
    prop = true,
    maxBagWorth = 500000,
    restricted = true,
    restrictType = 'item',
    restrictName = 'inactivekeycard',
  },
}