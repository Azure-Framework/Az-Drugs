local RES = GetCurrentResourceName()
local PATCH_VERSION = 'azfw-v3-sync'

Config = Config or {}


Config.World = Config.World or { Pots = {}, BaggingStations = {}, Shops = {}, WaterSources = {}, TrimmingStations = {} }
Config.Shop  = Config.Shop  or { Items = {} }
Config.Plants = Config.Plants or {}

local function dbg(...)
  if Config.Debug then print('[az-schedule1]', ...) end
end

local function dbgPurchase(fmt, ...)
  if not Config.Debug then return end
  local ok, msg = pcall(string.format, fmt, ...)
  if ok then
    print(("[az-schedule1][shop][%s] %s"):format(PATCH_VERSION, msg))
  else
    print('[az-schedule1][shop][' .. PATCH_VERSION .. ']', fmt, ...)
  end
end

local json = json or require("json")

CreateThread(function()
  Wait(0)
  print(("[az-schedule1][%s] loaded moneySystem=%s oxmysql=%s"):format(PATCH_VERSION, tostring(Config.MoneySystem or "none"), tostring(Config.OxMySQL or "oxmysql")))
end)




local function kvpKeyWorld() return "azs1:world:v1" end
local function kvpKeyPlayer(license) return ("azs1:player:v1:%s"):format(license) end





local function collectIds(src)
  local ids = { license=nil, license2=nil, fivem=nil, steam=nil }

  for _, id in ipairs(GetPlayerIdentifiers(src)) do
    if (not ids.license)  and id:sub(1,8) == "license:"  then ids.license  = id end
    if (not ids.license2) and id:sub(1,9) == "license2:" then ids.license2 = id end
    if (not ids.fivem)    and id:sub(1,6) == "fivem:"    then ids.fivem    = id end
    if (not ids.steam)    and id:sub(1,6) == "steam:"    then ids.steam    = id end
  end

  return ids
end


local function preferredId(ids, src)
  return (ids and (ids.license or ids.license2 or ids.fivem or ids.steam))
      or ("license:unknown:%d"):format(src or 0)
end


local function getLicense(src)
  return preferredId(collectIds(src), src)
end


local function moneySystem()
  local raw = tostring(Config.MoneySystem or "none"):lower()
  if raw == "az-fw" or raw == "az_fw" or raw == "azframework" then
    raw = "az-framework"
  end
  return raw
end

local function azFrameworkExportName()
  local cfg = Config.AzFramework or {}
  local configured = tostring(cfg.ExportName or "Az-Framework")
  if configured ~= "" and GetResourceState(configured) == "started" then
    return configured
  end

  local wanted = configured:lower()
  for i = 0, (GetNumResources() - 1) do
    local name = GetResourceByFindIndex(i)
    if type(name) == 'string' then
      local lower = name:lower()
      if GetResourceState(name) == 'started' and (lower == wanted or lower:gsub('[^a-z0-9]', '') == wanted:gsub('[^a-z0-9]', '') or lower:find('az%-framework', 1, false) or lower:find('azframework', 1, true)) then
        return name
      end
    end
  end

  return configured ~= "" and configured or "Az-Framework"
end

local function hasAzFramework()
  local res = azFrameworkExportName()
  return res ~= "" and GetResourceState(res) == "started"
end

local function getAzFrameworkStatus(src)
  local res = azFrameworkExportName()
  local state = (res ~= "" and GetResourceState(res)) or 'missing'
  local status = {
    resource = res,
    resourceState = state,
    frameworkReady = (res ~= "" and state == 'started'),
    discordId = nil,
    charId = nil,
    error = nil,
  }

  if not status.frameworkReady then
    status.error = 'framework_unavailable'
    return status
  end

  local okDid, did = pcall(function()
    return exports[res]:getDiscordID(src)
  end)
  local okCid, cid = pcall(function()
    return exports[res]:GetPlayerCharacter(src)
  end)

  status.discordId = okDid and tostring(did or '') or ''
  status.charId = okCid and tostring(cid or '') or ''

  if not okDid or not okCid then
    status.error = 'framework_export_failed'
  elseif status.discordId == '' then
    status.error = 'missing_discord_id'
  elseif status.charId == '' then
    status.error = 'no_character'
  end

  return status
end

local function getAzFrameworkIdentity(src)
  local status = getAzFrameworkStatus(src)
  if status.error then
    return nil, nil, nil
  end

  local did = tostring(status.discordId or '')
  local cid = tostring(status.charId or '')
  return ("azfw:%s:%s"):format(did, cid), did, cid
end

local function resolveStorageContext(src)
  local ids = collectIds(src)
  local fallbackKey = preferredId(ids, src)
  local primaryKey = fallbackKey
  local aliases = {}
  local seen = {}

  local function push(val)
    val = tostring(val or "")
    if val == "" or seen[val] then return end
    seen[val] = true
    aliases[#aliases + 1] = val
  end

  local did, cid = nil, nil

  if moneySystem() == "az-framework" then
    local fwKey, fwDid, fwCid = getAzFrameworkIdentity(src)
    if fwKey then
      primaryKey = fwKey
      did, cid = fwDid, fwCid
      push(fwKey)
    end
  end

  push(fallbackKey)
  push(ids.license)
  push(ids.license2)
  push(ids.fivem)
  push(ids.steam)

  return {
    primary = primaryKey,
    fallback = fallbackKey,
    aliases = aliases,
    discordId = did,
    charId = cid,
  }
end


local function kvpGetJson(key, fallback)
  local raw = GetResourceKvpString(key)
  if not raw or raw == "" then return fallback end
  local ok, data = pcall(json.decode, raw)
  if ok and data ~= nil then return data end
  return fallback
end

local function kvpSetJson(key, data)
  SetResourceKvp(key, json.encode(data))
end





local world = kvpGetJson(kvpKeyWorld(), { pots = {}, lamps = {}, tables = {} })


local players = {}

local function defaultPlayerData()
  return {
    buds = {},         
    bagged = {},       
    bags = 0,          
    mixers = {},       
    seeds = {},        
    money = 0,         

    
    pots = 0,
    lamps = 0,
    tables = 0,
    dirt = 0,
    fertilizer = 0,
    watering_can = 0,
    water_jug = 0,
    trimmers = 0,
    coca_leaf = 0,
    coke_cut = 0,
    coke_bagged = {},
    cutters = {},
    supplies = {},
  }
end

local function normalizePlayerData(d)
  if type(d) ~= "table" then d = {} end
  d.buds = type(d.buds)=="table" and d.buds or {}
  d.bagged = type(d.bagged)=="table" and d.bagged or {}
  d.mixers = type(d.mixers)=="table" and d.mixers or {}
  d.seeds = type(d.seeds)=="table" and d.seeds or {}
  d.money = tonumber(d.money or 0) or 0
  d.bags = tonumber(d.bags or 0) or 0
  d.pots = tonumber(d.pots or 0) or 0
  d.lamps = tonumber(d.lamps or 0) or 0
  d.tables = tonumber(d.tables or 0) or 0
  d.dirt = tonumber(d.dirt or 0) or 0
  d.fertilizer = tonumber(d.fertilizer or 0) or 0
  d.water_jug = tonumber(d.water_jug or 0) or 0
  d.watering_can = tonumber(d.watering_can or 0) or 0
  d.trimmers = tonumber(d.trimmers or 0) or 0
  d.coca_leaf = tonumber(d.coca_leaf or 0) or 0
  d.coke_cut = tonumber(d.coke_cut or 0) or 0
  d.coke_bagged = type(d.coke_bagged)=="table" and d.coke_bagged or {}
  d.cutters = type(d.cutters)=="table" and d.cutters or {}
  d.supplies = type(d.supplies)=="table" and d.supplies or {}
  return d
end




local function hasOx()
  return Config.Storage == "mysql" and (Config.OxMySQL or "") ~= "" and GetResourceState(Config.OxMySQL) == "started"
end

local function dbExec(query, params, cb)
  if not hasOx() then
    if cb then cb(nil) end
    return
  end
  exports[Config.OxMySQL]:execute(query, params or {}, cb or function() end)
end

local function dbScalar(query, params, cb)
  if not hasOx() then
    cb(nil); return
  end
  exports[Config.OxMySQL]:scalar(query, params or {}, cb)
end

local function dbSingle(query, params, cb)
  if not hasOx() then
    cb(nil); return
  end
  params = params or {}

  if MySQL and MySQL.single then
    return MySQL.single(query, params, cb)
  end

  if MySQL and MySQL.query then
    return MySQL.query(query, params, function(rows)
      cb((rows and rows[1]) or nil)
    end)
  end

  if exports[Config.OxMySQL] and exports[Config.OxMySQL].single then
    return exports[Config.OxMySQL]:single(query, params, cb)
  end

  exports[Config.OxMySQL]:query(query, params, function(rows)
    cb((rows and rows[1]) or nil)
  end)
end

local function await(cbfn)
  local done, result = false, nil
  cbfn(function(r)
    result = r
    done = true
  end)
  while not done do Wait(0) end
  return result
end

local function ensureTables()
  if not hasOx() then return end
  dbExec([[
    CREATE TABLE IF NOT EXISTS azs1_players (
      identifier VARCHAR(128) NOT NULL PRIMARY KEY,
      data LONGTEXT NOT NULL,
      updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )
  ]])
  dbExec("ALTER TABLE azs1_players MODIFY identifier VARCHAR(128) NOT NULL")
end

CreateThread(function()
  Wait(250)
  ensureTables()
end)

local function dbLoadPlayer(identifier, cb)
  dbSingle("SELECT data FROM azs1_players WHERE identifier=? LIMIT 1", {identifier}, function(row)
    if row and row.data then
      local ok, parsed = pcall(json.decode, row.data)
      if ok and type(parsed) == "table" then cb(parsed); return end
    end
    cb(nil)
  end)
end

local function dbSavePlayer(identifier, data)
  dbExec("INSERT INTO azs1_players (identifier, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data=VALUES(data)", {identifier, json.encode(data)})
end


local function loadPlayer(src)
  local ctx = resolveStorageContext(src)
  local key = ctx.primary

  if hasOx() then
    local row = await(function(done)
      dbSingle("SELECT data FROM azs1_players WHERE identifier = ? LIMIT 1", { key }, done)
    end)

    if (not row) or (not row.data) or row.data == "" then
      for _, alt in ipairs(ctx.aliases or {}) do
        if alt and alt ~= key then
          local row2 = await(function(done)
            dbSingle("SELECT data FROM azs1_players WHERE identifier = ? LIMIT 1", { alt }, done)
          end)
          if row2 and row2.data and row2.data ~= "" then
            dbExec("INSERT INTO azs1_players (identifier, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)", { key, row2.data })
            row = row2
            break
          end
        end
      end
    end

    local pdata = nil
    if row and row.data and row.data ~= "" then
      local ok, decoded = pcall(json.decode, row.data)
      if ok and type(decoded) == "table" then pdata = decoded end
    end
    if not pdata then
      pdata = defaultPlayerData()
      dbExec("INSERT INTO azs1_players (identifier, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)", { key, json.encode(pdata) })
    end

    pdata = normalizePlayerData(pdata)
    players[src] = { key = key, lic = key, aliases = ctx.aliases or { key }, data = pdata, discordId = ctx.discordId, charId = ctx.charId }
    return players[src]
  end

  local pdata = kvpGetJson(kvpKeyPlayer(key), nil)
  if not pdata then
    for _, alt in ipairs(ctx.aliases or {}) do
      if alt and alt ~= key then
        pdata = kvpGetJson(kvpKeyPlayer(alt), nil)
        if pdata then
          kvpSetJson(kvpKeyPlayer(key), pdata)
          break
        end
      end
    end
  end

  pdata = normalizePlayerData(pdata or defaultPlayerData())
  players[src] = { key = key, lic = key, aliases = ctx.aliases or { key }, data = pdata, discordId = ctx.discordId, charId = ctx.charId }
  return players[src]
end

local function savePlayer(src)
  local p = players[src]
  if not p then return end
  p.data = normalizePlayerData(p.data)

  local key = tostring(p.key or p.lic or "")
  if key == "" then return end

  if hasOx() then
    dbExec("INSERT INTO azs1_players (identifier, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)", { key, json.encode(p.data) })
    return
  end

  kvpSetJson(kvpKeyPlayer(key), p.data)
end

local function getPlayer(src)
  local ctx = resolveStorageContext(src)
  local currentKey = tostring(ctx.primary or "")
  local cached = players[src]

  if cached and tostring(cached.key or cached.lic or "") ~= currentKey then
    savePlayer(src)
    players[src] = nil
    cached = nil
  end

  if cached then
    cached.aliases = ctx.aliases or cached.aliases or { cached.key or cached.lic }
    cached.discordId = ctx.discordId or cached.discordId
    cached.charId = ctx.charId or cached.charId
    return cached
  end

  return loadPlayer(src)
end

local function playerOwnsRecord(p, owner)
  if not p then return false end
  owner = tostring(owner or "")
  if owner == "" then return false end

  local aliases = p.aliases or { p.key or p.lic }
  for i = 1, #aliases do
    if tostring(aliases[i]) == owner then
      return true
    end
  end

  return false
end

local function saveWorld()
  kvpSetJson(kvpKeyWorld(), world)
end

local function notify(src, msg)
  TriggerClientEvent("azs1:notify", src, msg)
end

local function broadcastWorld()
  TriggerClientEvent("azs1:world:sync", -1, world)
end

local function broadcastPlayer(src)
  local p = players[src]
  if not p then return end
  TriggerClientEvent("azs1:player:sync", src, p.data)
end




local function getPrice(itemKey)
  local it = Config.ShopItems and Config.ShopItems[itemKey]
  return it and (it.price or 0) or 0
end


local function getSellPrice(kind, strainKey)
  local prices = Config.SellPrices or {}
  local bucket = prices[kind] or {}
  local direct = tonumber(bucket[strainKey] or 0) or 0
  if direct > 0 then return direct end
  local fallback = tonumber(bucket.default or 0) or 0
  if fallback > 0 then return fallback end
  return kind == "bagged" and 125 or 50
end




local function getStrainDef(strainKey)
  local strains = Config.Strains or {}
  return strains[tostring(strainKey or "")]
end

local function isCocaStrain(strainKey)
  local def = getStrainDef(strainKey)
  if not def then return false end
  local category = tostring(def.category or def.type or ""):lower()
  return category == "coca" or category == "coke" or category == "cocaine"
end

local function getStrainLabel(strainKey)
  local def = getStrainDef(strainKey)
  if def and def.label then return tostring(def.label) end
  local variants = (Config.Coke and Config.Coke.Variants) or {}
  if variants[tostring(strainKey or "")] and variants[tostring(strainKey or "")].label then
    return tostring(variants[tostring(strainKey or "")].label)
  end
  return tostring(strainKey or "Unknown")
end

local function getStrainYield(strainKey, fallback)
  local def = getStrainDef(strainKey)
  local y = tonumber(def and def.baseYield or fallback or 6) or tonumber(fallback or 6) or 6
  return math.max(1, math.floor(y))
end

local function ensureStoreTable(root, key)
  root[key] = type(root[key]) == "table" and root[key] or {}
  return root[key]
end

local function inventoryCount(p, itemType, strainKey)
  if not p or not p.data then return 0 end
  local key = tostring(strainKey or "")
  if itemType == "coke_bagged" then
    local store = ensureStoreTable(p.data, "coke_bagged")
    return math.floor(tonumber(store[key] or 0) or 0)
  end
  local store = p.data[itemType]
  if type(store) ~= "table" then return 0 end
  return math.floor(tonumber(store[key] or 0) or 0)
end

local function removeInventoryItem(p, itemType, strainKey, amount)
  amount = math.max(0, math.floor(tonumber(amount or 0) or 0))
  if amount <= 0 then return false end
  local key = tostring(strainKey or "")
  if itemType == "coke_bagged" then
    local store = ensureStoreTable(p.data, "coke_bagged")
    if (tonumber(store[key] or 0) or 0) < amount then return false end
    store[key] = math.max(0, (tonumber(store[key] or 0) or 0) - amount)
    return true
  end
  local store = p.data[itemType]
  if type(store) ~= "table" then return false end
  if (tonumber(store[key] or 0) or 0) < amount then return false end
  store[key] = math.max(0, (tonumber(store[key] or 0) or 0) - amount)
  return true
end

local function frameworkMoneyTable()
  local cfg = Config.AzFramework or {}
  local tbl = tostring(cfg.MoneyTable or 'econ_user_money')
  if tbl == '' then tbl = 'econ_user_money' end
  return tbl
end

local function getFrameworkCash(src, cb)
  cb = cb or function() end

  local status = getAzFrameworkStatus(src)
  if status.error then
    cb(false, 0, status.error, status)
    return
  end

  if not hasOx() then
    cb(false, 0, 'missing_oxmysql', status)
    return
  end

  local moneyTable = frameworkMoneyTable()
  dbgPurchase('framework cash query src=%s table=%s discord=%s char=%s', tostring(src), tostring(moneyTable), tostring(status.discordId or ''), tostring(status.charId or ''))

  local ok, rowOrErr = pcall(function()
    local query = ("SELECT cash FROM `%s` WHERE discordid=? AND charid=? LIMIT 1"):format(moneyTable)
    local params = { status.discordId, status.charId }

    if MySQL and MySQL.single and MySQL.single.await then
      return MySQL.single.await(query, params)
    end

    if MySQL and MySQL.query and MySQL.query.await then
      local rows = MySQL.query.await(query, params)
      return rows and rows[1] or nil
    end

    local p = promise.new()
    dbSingle(query, params, function(row)
      p:resolve(row)
    end)
    return Citizen.Await(p)
  end)

  if not ok then
    dbgPurchase('framework cash query exception src=%s err=%s', tostring(src), tostring(rowOrErr))
    cb(false, 0, 'framework_db_query_failed', status)
    return
  end

  local row = rowOrErr
  if row == nil then
    dbgPurchase('framework cash row missing src=%s discord=%s char=%s table=%s (treating as 0)', tostring(src), tostring(status.discordId or ''), tostring(status.charId or ''), tostring(moneyTable))
    cb(true, 0, nil, status)
    return
  end

  local cash = math.floor(tonumber(row.cash or 0) or 0)
  dbgPurchase('framework cash row src=%s cash=%s table=%s', tostring(src), tostring(cash), tostring(moneyTable))
  cb(true, cash, nil, status)
end

local function addSaleMoney(src, amount, reason)
  amount = math.floor(tonumber(amount or 0) or 0)
  if amount <= 0 then return true end

  if moneySystem() == "az-framework" then
    local status = getAzFrameworkStatus(src)
    if status.error then
      dbgPurchase('addMoney blocked src=%s amount=%s err=%s resource=%s state=%s discord=%s char=%s', tostring(src), tostring(amount), tostring(status.error), tostring(status.resource or ''), tostring(status.resourceState or ''), tostring(status.discordId or ''), tostring(status.charId or ''))
      return false
    end
    local res = status.resource or azFrameworkExportName()
    local ok, result = pcall(function()
      return exports[res]:addMoney(src, amount)
    end)
    dbgPurchase('addMoney src=%s amount=%s result=%s callOk=%s reason=%s', tostring(src), tostring(amount), tostring(result), tostring(ok), tostring(reason or ''))
    return ok and result ~= false
  end

  if Config.MoneySystem == "az-econ" then
    local exp = Config.AzEcon and Config.AzEcon.ExportName or "az-econ"
    local fn = Config.AzEcon and Config.AzEcon.AddMoneyFn or "addMoney"
    local ok = pcall(function()
      exports[exp][fn](src, amount, reason or "az-schedule1:sell")
    end)
    if ok then return true end
  end

  local p = getPlayer(src)
  if not p then return false end
  p.data.money = math.max(0, math.floor(tonumber(p.data.money or 0) or 0) + amount)
  return true
end

local function canAfford(src, cost, cb)
  cb = cb or function() end
  cost = math.floor(tonumber(cost or 0) or 0)
  if cost <= 0 or moneySystem() == "none" then
    cb(true, nil)
    return
  end

  if moneySystem() == "az-framework" then
    getFrameworkCash(src, function(ok, cash, err, status)
      if not ok then
        dbgPurchase('canAfford failed src=%s err=%s resource=%s state=%s discord=%s char=%s', tostring(src), tostring(err), tostring(status and status.resource or ''), tostring(status and status.resourceState or ''), tostring(status and status.discordId or ''), tostring(status and status.charId or ''))
        cb(false, err or "framework_unavailable")
        return
      end
      dbgPurchase('canAfford src=%s cost=%s cash=%s', tostring(src), tostring(cost), tostring(cash))
      cb(cash >= cost, cash >= cost and nil or 'not_enough_money')
    end)
    return
  end

  local p = getPlayer(src)
  if not p then
    cb(false, "missing_player")
    return
  end

  cb((p.data.money or 0) >= cost, nil)
end

local function takeMoney(src, cost, cb)
  cb = cb or function() end
  cost = math.floor(tonumber(cost or 0) or 0)
  if cost <= 0 or moneySystem() == "none" then
    cb(true, nil)
    return
  end

  if moneySystem() == "az-framework" then
    local status = getAzFrameworkStatus(src)
    if status.error then
      dbgPurchase('takeMoney blocked src=%s err=%s resource=%s state=%s discord=%s char=%s', tostring(src), tostring(status.error), tostring(status.resource or ''), tostring(status.resourceState or ''), tostring(status.discordId or ''), tostring(status.charId or ''))
      cb(false, status.error)
      return
    end

    canAfford(src, cost, function(ok, err)
      if not ok then
        cb(false, err or "not_enough_money")
        return
      end

      local res = status.resource or azFrameworkExportName()
      local callOk, result = pcall(function()
        return exports[res]:deductMoney(src, cost)
      end)
      dbgPurchase('deductMoney src=%s cost=%s result=%s callOk=%s', tostring(src), tostring(cost), tostring(result), tostring(callOk))
      cb(callOk and result ~= false, (callOk and result ~= false) and nil or "framework_call_failed")
    end)
    return
  end

  local p = getPlayer(src)
  if not p then
    cb(false, "missing_player")
    return
  end

  p.data.money = math.max(0, (p.data.money or 0) - cost)
  cb(true, nil)
end

local function grantShopItem(p, itemKey)
  itemKey = tostring(itemKey or "")

  if itemKey:find("^seed:") then
    local strain = itemKey:gsub("^seed:", "")
    p.data.seeds[strain] = (p.data.seeds[strain] or 0) + 1
    return true, ("Bought 1 seed (%s)"):format(strain)
  elseif itemKey == "empty_bag" then
    local it = (Config.ShopItems and Config.ShopItems[itemKey]) or {}
    local amt = tonumber(it.amount or 10) or 10
    p.data.bags = (p.data.bags or 0) + amt
    return true, ("Bought %d empty bags"):format(amt)
  elseif itemKey:find("^mixer:") then
    local mk = itemKey:gsub("^mixer:", "")
    p.data.mixers[mk] = (p.data.mixers[mk] or 0) + 1
    return true, ("Bought 1 mixer (%s)"):format(mk)
  elseif itemKey == "mixer:basic" then
    p.data.mixers["basic"] = (p.data.mixers["basic"] or 0) + 1
    return true, "Bought 1 mixer (basic)"
  elseif itemKey == "dirt" then
    p.data.dirt = (p.data.dirt or 0) + 1
    return true, "Bought 1 bag of dirt"
  elseif itemKey == "fertilizer" then
    p.data.fertilizer = (p.data.fertilizer or 0) + 1
    return true, "Bought 1 fertilizer"
  elseif itemKey == "pot" then
    p.data.pots = (p.data.pots or 0) + 1
    return true, "Bought 1 pot"
  elseif itemKey == "lamp" then
    p.data.lamps = (p.data.lamps or 0) + 1
    return true, "Bought 1 grow lamp"
  elseif itemKey == "bag_table" then
    p.data.tables = (p.data.tables or 0) + 1
    return true, "Bought 1 bagging table"
  elseif itemKey == "watering_can" then
    p.data.watering_can = (p.data.watering_can or 0) + 1
    return true, "Bought 1 watering can"
  elseif itemKey == "water_jug" then
    p.data.water_jug = (p.data.water_jug or 0) + 1
    return true, "Bought 1 water jug"
  elseif itemKey == "trimmers" then
    p.data.trimmers = (p.data.trimmers or 0) + 1
    return true, "Bought 1 trimmers"
  elseif itemKey:find("^supply:") then
    local sk = itemKey:gsub("^supply:", "")
    p.data.supplies = type(p.data.supplies) == "table" and p.data.supplies or {}
    p.data.supplies[sk] = (p.data.supplies[sk] or 0) + 1
    return true, ("Bought 1 supply (%s)"):format(sk)
  elseif itemKey:find("^cutter:") then
    local ck = itemKey:gsub("^cutter:", "")
    p.data.cutters = type(p.data.cutters) == "table" and p.data.cutters or {}
    p.data.cutters[ck] = (p.data.cutters[ck] or 0) + 1
    return true, ("Bought 1 cutter (%s)"):format(ck)
  end

  return false, "Unknown item"
end




RegisterNetEvent("azs1:shop:buy", function(itemKey)
  local src = source
  dbgPurchase('shop click src=%s item=%s moneySystem=%s', tostring(src), tostring(itemKey), tostring(moneySystem()))
  local p = getPlayer(src)
  if not p then return end

  p.data = normalizePlayerData(p.data)
  itemKey = tostring(itemKey or "")
  if not (Config.ShopItems and Config.ShopItems[itemKey]) then
    notify(src, "Unknown item")
    return
  end

  local price = math.floor(tonumber(getPrice(itemKey) or 0) or 0)

  local function finalizePurchase()
    local ok, msg = grantShopItem(p, itemKey)
    if not ok then
      notify(src, msg or "Unknown item")
      return
    end

    dbg("BUY src=%d item=%s pots=%d dirt=%d fert=%d lamps=%d tables=%d bags=%d", src, tostring(itemKey), tonumber(p.data.pots or 0), tonumber(p.data.dirt or 0), tonumber(p.data.fertilizer or 0), tonumber(p.data.lamps or 0), tonumber(p.data.tables or 0), tonumber(p.data.bags or 0))

    savePlayer(src)
    broadcastPlayer(src)
    notify(src, msg)
  end

  canAfford(src, price, function(afford, affordErr)
    if not afford then
      dbgPurchase('purchase denied src=%s item=%s price=%s reason=%s', tostring(src), tostring(itemKey), tostring(price), tostring(affordErr))
      local msg = 'Not enough money'
      if moneySystem() == 'az-framework' and affordErr and affordErr ~= 'not_enough_money' then
        if affordErr == 'missing_discord_id' then
          msg = 'Az-Framework has no Discord ID for this player.'
        elseif affordErr == 'no_character' then
          msg = 'Az-Framework says no character is selected.'
        elseif affordErr == 'framework_unavailable' then
          msg = 'Az-Framework resource is not started.'
        elseif affordErr == 'framework_export_failed' then
          msg = 'Az-Framework export call failed.'
        elseif affordErr == 'framework_timeout' then
          msg = 'Az-Framework money request timed out.'
        elseif affordErr == 'missing_oxmysql' then
          msg = 'oxmysql is not started for the drugs resource.'
        elseif affordErr == 'framework_db_query_failed' then
          msg = 'Az-Framework money query failed.'
        else
          msg = 'Money system unavailable.'
        end
      end
      notify(src, msg)
      return
    end

    takeMoney(src, price, function(paid, payErr)
      if not paid then
        dbgPurchase('payment failed src=%s item=%s price=%s reason=%s', tostring(src), tostring(itemKey), tostring(price), tostring(payErr))
        local msg = 'Not enough money'
        if moneySystem() == 'az-framework' and payErr and payErr ~= 'not_enough_money' then
          if payErr == 'missing_discord_id' then
            msg = 'Az-Framework has no Discord ID for this player.'
          elseif payErr == 'no_character' then
            msg = 'Az-Framework says no character is selected.'
          elseif payErr == 'framework_unavailable' then
            msg = 'Az-Framework resource is not started.'
          elseif payErr == 'framework_export_failed' then
            msg = 'Az-Framework export call failed.'
          elseif payErr == 'framework_timeout' then
            msg = 'Az-Framework money request timed out.'
          elseif payErr == 'missing_oxmysql' then
            msg = 'oxmysql is not started for the drugs resource.'
          elseif payErr == 'framework_db_query_failed' then
            msg = 'Az-Framework money query failed.'
          else
            msg = 'Could not process payment.'
          end
        end
        notify(src, msg)
        return
      end

      finalizePurchase()
    end)
  end)
end)




local function countOwned(kind, ownerRef)
  local t = world[kind] or {}
  local c = 0
  for _, obj in pairs(t) do
    local owner = obj and obj.owner or nil
    if type(ownerRef) == "table" then
      if playerOwnsRecord(ownerRef, owner) then
        c = c + 1
      end
    elseif owner and owner == ownerRef then
      c = c + 1
    end
  end
  return c
end

local function newId(prefix)
  return ("%s_%d_%d"):format(prefix, os.time(), math.random(1000,9999))
end

RegisterNetEvent("azs1:world:place", function(kind, coords, heading)
  local src = source
  local p = getPlayer(src)
  kind = tostring(kind or "")
  if type(coords) ~= "table" then return end
  heading = tonumber(heading or 0.0) or 0.0

  if kind == "pots" then
    if (p.data.pots or 0) <= 0 then return notify(src, "You don't have a pot. Buy one at the shop.") end
    if countOwned("pots", p) >= (Config.World.MaxPotsPerPlayer or 20) then return notify(src, "Pot limit reached.") end
    p.data.pots = (p.data.pots or 0) - 1

    local id = newId("pot")
    world.pots[id] = {
      id=id, owner=p.lic,
      x=coords.x, y=coords.y, z=coords.z,
      h=heading,
      strain=nil,
      growth=0.0,
      water=0.0,
      fert=0.0,
      stage=0,
      dead=false,
      hasDirt=false,
      dirtTicks=0,
      belowTicks=0
    }
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Pot placed.")
    return
  end

  if kind == "lamps" then
    if (p.data.lamps or 0) <= 0 then return notify(src, "You don't have a lamp. Buy one at the shop.") end
    if countOwned("lamps", p) >= (Config.World.MaxLampsPerPlayer or 10) then return notify(src, "Lamp limit reached.") end
    p.data.lamps = (p.data.lamps or 0) - 1

    local id = newId("lamp")
    world.lamps[id] = { id=id, owner=p.lic, x=coords.x, y=coords.y, z=coords.z, h=heading }
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Lamp placed.")
    return
  end

  if kind == "tables" then
    if (p.data.tables or 0) <= 0 then return notify(src, "You don't have a table. Buy one at the shop.") end
    if countOwned("tables", p) >= (Config.World.MaxBagTablesPerPlayer or 3) then return notify(src, "Table limit reached.") end
    p.data.tables = (p.data.tables or 0) - 1

    local id = newId("table")
    world.tables[id] = { id=id, owner=p.lic, x=coords.x, y=coords.y, z=coords.z, h=heading }
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Bagging table placed.")
    return
  end
end)


RegisterNetEvent("azs1:world:pickup", function(kind, objectId)
  local src = source
  local p = getPlayer(src)
  kind = tostring(kind or "")
  objectId = tostring(objectId or "")

  if kind == "pots" then
    local pot = world.pots[objectId]
    if not pot then return end
    if not playerOwnsRecord(p, pot.owner) then return notify(src, "You do not own that pot.") end
    if pot.strain and not (Config.WorldPickup and Config.WorldPickup.AllowPlantedPots) then
      return notify(src, "You cannot pick up a planted pot.")
    end
    p.data.pots = (p.data.pots or 0) + 1
    if pot.hasDirt and (Config.WorldPickup == nil or Config.WorldPickup.ReturnDirtOnPotPickup ~= false) then
      p.data.dirt = (p.data.dirt or 0) + 1
    end
    world.pots[objectId] = nil
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Picked up pot.")
    return
  end

  if kind == "lamps" then
    local lamp = world.lamps[objectId]
    if not lamp then return end
    if not playerOwnsRecord(p, lamp.owner) then return notify(src, "You do not own that lamp.") end
    p.data.lamps = (p.data.lamps or 0) + 1
    world.lamps[objectId] = nil
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Picked up lamp.")
    return
  end

  if kind == "tables" then
    local tbl = world.tables[objectId]
    if not tbl then return end
    if not playerOwnsRecord(p, tbl.owner) then return notify(src, "You do not own that table.") end
    p.data.tables = (p.data.tables or 0) + 1
    world.tables[objectId] = nil
    saveWorld(); savePlayer(src)
    broadcastWorld(); broadcastPlayer(src)
    notify(src, "Picked up table.")
    return
  end
end)




RegisterNetEvent("azs1:pot:addDirt", function(potId)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if pot.strain then return notify(src, "Already planted.") end
  if pot.hasDirt then return notify(src, "Pot already has dirt.") end
  if (p.data.dirt or 0) <= 0 then return notify(src, "You need dirt. Buy it at the shop.") end

  p.data.dirt = (p.data.dirt or 0) - 1
  pot.hasDirt = true
  pot.water = 0.0
  pot.fert  = 0.0

  saveWorld(); savePlayer(src)
  broadcastWorld(); broadcastPlayer(src)
  notify(src, "Added dirt to pot.")
end)

RegisterNetEvent("azs1:pot:plant", function(potId, strainKey)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  strainKey = tostring(strainKey or "")

  local pot = world.pots[potId]
  if not pot then return end
  if pot.dead then return notify(src, "This plant is dead.") end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.strain ~= nil then return notify(src, "Already planted.") end
  if not pot.hasDirt then return notify(src, "This pot needs dirt first.") end

  if (p.data.seeds[strainKey] or 0) <= 0 then return notify(src, "You don't have that seed.") end
  p.data.seeds[strainKey] = (p.data.seeds[strainKey] or 0) - 1
  pot.strain = strainKey
  pot.growth = 0.0
  pot.water = 50.0
  pot.fert  = 50.0
  pot.belowTicks = 0
  pot.dead = false

  saveWorld(); savePlayer(src)
  broadcastWorld(); broadcastPlayer(src)
  notify(src, ("Planted %s."):format(strainKey))
end)

RegisterNetEvent("azs1:pot:water", function(potId)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end
  if (p.data.watering_can or 0) <= 0 then
    if (p.data.water_jug or 0) <= 0 then
      return notify(src, "You need a watering can or a water jug. Buy it at the shop.")
    end
    p.data.water_jug = math.max(0, (p.data.water_jug or 0) - 1)
  end

  pot.water = math.min(100.0, (pot.water or 0) + 25.0)
  saveWorld()
  broadcastWorld()
  notify(src, "Watered (+25).")
end)


RegisterNetEvent("azs1:pot:waterPour", function(potId, delta)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end
  if (p.data.watering_can or 0) <= 0 then return notify(src, "You need a watering can. Buy it at the shop.") end



  delta = tonumber(delta or 0) or 0
  if delta <= 0 then return end
  pot.water = math.min(100.0, (pot.water or 0) + delta)

  saveWorld()
  broadcastWorld()
end)


RegisterNetEvent("azs1:pot:fert", function(potId)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end

  if (p.data.fertilizer or 0) <= 0 then return notify(src, "You need fertilizer. Buy it at the shop.") end
  p.data.fertilizer = (p.data.fertilizer or 0) - 1
  pot.fert = math.min(100.0, (pot.fert or 0) + 25.0)
  saveWorld()
  broadcastWorld()
  notify(src, "Fertilized (+25).")
end)


RegisterNetEvent("azs1:pot:fertPour", function(potId, delta)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end

  delta = tonumber(delta or 0) or 0
  if delta <= 0 then return end

  if (p.data.fertilizer or 0) <= 0 then return notify(src, "You need fertilizer. Buy it at the shop.") end

  
  p.data.fertilizer = (p.data.fertilizer or 0) - 1
  pot.fert = math.min(100.0, (pot.fert or 0) + delta)

  saveWorld()
  savePlayer(src)
  broadcastWorld()
  broadcastPlayer(src)
end)


RegisterNetEvent("azs1:pot:trim", function(potId)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end
  if (pot.growth or 0) < 35.0 then return notify(src, "Too early to trim.") end

  if (p.data.trimmers or 0) <= 0 then return notify(src, "You need trimmers. Buy them at the shop.") end

  
  pot.growth = math.min(100.0, (pot.growth or 0) + 3.0)
  saveWorld()
  broadcastWorld()
  notify(src, "Trimmed (+3% growth).")
end)

RegisterNetEvent("azs1:pot:harvest", function(potId)
  local src = source
  local p = getPlayer(src)
  potId = tostring(potId or "")
  local pot = world.pots[potId]
  if not pot then return end
  if not playerOwnsRecord(p, pot.owner) then return notify(src, "Not your pot.") end
  if pot.dead then return notify(src, "Plant is dead.") end
  if not pot.strain then return notify(src, "Nothing planted.") end
  if (pot.growth or 0) < 100.0 then return notify(src, "Not ready.") end

  local strain = pot.strain
  local yield = getStrainYield(strain, 6)
  if isCocaStrain(strain) then
    p.data.coca_leaf = (p.data.coca_leaf or 0) + yield
  else
    p.data.buds[strain] = (p.data.buds[strain] or 0) + yield
  end

  pot.strain = nil
  pot.growth = 0.0
  pot.water = 0.0
  pot.fert  = 0.0
  pot.hasDirt = true
  pot.belowTicks = 0
  pot.dead = false

  saveWorld(); savePlayer(src)
  broadcastWorld(); broadcastPlayer(src)
  if isCocaStrain(strain) then
    notify(src, ("Harvested %d coca leaf (%s)."):format(yield, getStrainLabel(strain)))
  else
    notify(src, ("Harvested %d buds (%s)."):format(yield, getStrainLabel(strain)))
  end
end)


RegisterNetEvent("azs1:bag:one", function(strainKey)
  local src = source
  local p = getPlayer(src)
  strainKey = tostring(strainKey or "")
  if (p.data.buds[strainKey] or 0) <= 0 then return notify(src, "No buds.") end
  if (p.data.bags or 0) <= 0 then return notify(src, "No empty bags.") end

  p.data.buds[strainKey] = (p.data.buds[strainKey] or 0) - 1
  p.data.bags = (p.data.bags or 0) - 1
  p.data.bagged = p.data.bagged or {}
  p.data.bagged[strainKey] = (p.data.bagged[strainKey] or 0) + 1

  local strainLabel = getStrainLabel(strainKey)

  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Bagged 1 %s."):format(strainLabel))
end)


RegisterNetEvent("azs1:sell:product", function(itemType, strainKey, amountMode)
  local src = source
  local p = getPlayer(src)
  itemType = tostring(itemType or "")
  strainKey = tostring(strainKey or "")
  amountMode = tostring(amountMode or "one")

  if itemType ~= "buds" and itemType ~= "bagged" and itemType ~= "coke_bagged" then
    return notify(src, "Invalid product type.")
  end

  local store
  if itemType == "coke_bagged" then
    p.data.coke_bagged = type(p.data.coke_bagged) == "table" and p.data.coke_bagged or {}
    store = p.data.coke_bagged
  else
    store = p.data[itemType]
    if type(store) ~= "table" then
      p.data[itemType] = {}
      store = p.data[itemType]
    end
  end

  local owned = math.floor(tonumber(store[strainKey] or 0) or 0)
  if owned <= 0 then
    return notify(src, "You do not have any of that product.")
  end

  local amount = 1
  if amountMode == "all" then amount = owned end
  amount = math.max(1, math.min(owned, math.floor(tonumber(amount) or 1)))

  local each = getSellPrice(itemType, strainKey)
  local total = amount * each
  if total <= 0 then
    return notify(src, "Invalid sale price.")
  end

  local paid = addSaleMoney(src, total, ("az-schedule1:sell:%s"):format(itemType))
  if not paid then
    return notify(src, "Could not complete the sale right now.")
  end

  store[strainKey] = math.max(0, owned - amount)

  local strainLabel = getStrainLabel(strainKey)

  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Sold %dx %s for $%d."):format(amount, strainLabel, total))
end)


RegisterNetEvent("azs1:mix:do", function(inStrain, mixerKey)
  local src = source
  local p = getPlayer(src)
  inStrain = tostring(inStrain or "")
  mixerKey = tostring(mixerKey or "")
  if (p.data.buds[inStrain] or 0) <= 0 then return notify(src, "No buds.") end
  if (p.data.mixers[mixerKey] or 0) <= 0 then return notify(src, "No mixer.") end

  local recipe = Config.MixRecipes and Config.MixRecipes[inStrain] and Config.MixRecipes[inStrain][mixerKey]
  if not recipe then return notify(src, "No recipe.") end

  p.data.buds[inStrain] = (p.data.buds[inStrain] or 0) - 1
  p.data.mixers[mixerKey] = (p.data.mixers[mixerKey] or 0) - 1

  local out = recipe.outStrain
  local outBuds = recipe.outBuds or 2
  p.data.buds[out] = (p.data.buds[out] or 0) + outBuds
  if recipe.bonusSeeds then
    p.data.seeds[out] = (p.data.seeds[out] or 0) + (recipe.bonusSeeds or 0)
  end

  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Mixed into %s (+%d buds)."):format(getStrainLabel(out), outBuds))
end)

RegisterNetEvent("azs1:coke:process", function(amountMode)
  local src = source
  local p = getPlayer(src)
  amountMode = tostring(amountMode or "one")
  p.data.supplies = type(p.data.supplies) == "table" and p.data.supplies or {}

  local cfg = (Config.Coke and Config.Coke.Process) or {}
  local leafPer = math.max(1, math.floor(tonumber(cfg.LeafPerBatch or 3) or 3))
  local outCut = math.max(1, math.floor(tonumber(cfg.OutputCut or 2) or 2))
  local maxBatches = math.floor((tonumber(p.data.coca_leaf or 0) or 0) / leafPer)
  local reqSupplies = cfg.Supplies or { acetone = 1, kerosene = 1, lime = 1 }

  for key, need in pairs(reqSupplies) do
    local have = tonumber(p.data.supplies[key] or 0) or 0
    maxBatches = math.min(maxBatches, math.floor(have / math.max(1, math.floor(tonumber(need or 1) or 1))))
  end
  if maxBatches <= 0 then return notify(src, "You need coca leaf and processing supplies.") end

  local batches = (amountMode == "all") and maxBatches or 1
  batches = math.max(1, math.min(maxBatches, math.floor(tonumber(batches) or 1)))
  p.data.coca_leaf = math.max(0, (tonumber(p.data.coca_leaf or 0) or 0) - (batches * leafPer))
  for key, need in pairs(reqSupplies) do
    p.data.supplies[key] = math.max(0, (tonumber(p.data.supplies[key] or 0) or 0) - (batches * (math.max(1, math.floor(tonumber(need or 1) or 1)))))
  end
  p.data.coke_cut = (tonumber(p.data.coke_cut or 0) or 0) + (batches * outCut)
  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Processed %d batch(es) into %d cut."):format(batches, batches * outCut))
end)

RegisterNetEvent("azs1:coke:bag", function(amountMode)
  local src = source
  local p = getPlayer(src)
  amountMode = tostring(amountMode or "one")
  local bagCfg = (Config.Coke and Config.Coke.Bag) or {}
  local cutPerBag = math.max(1, math.floor(tonumber(bagCfg.CutPerBag or 1) or 1))
  local variant = tostring(bagCfg.DefaultVariant or "pure_white")
  local maxBags = math.min(math.floor((tonumber(p.data.coke_cut or 0) or 0) / cutPerBag), math.floor(tonumber(p.data.bags or 0) or 0))
  if maxBags <= 0 then return notify(src, "You need coke cut and empty baggies.") end

  local amount = (amountMode == "all") and maxBags or 1
  amount = math.max(1, math.min(maxBags, math.floor(tonumber(amount) or 1)))
  p.data.coke_cut = math.max(0, (tonumber(p.data.coke_cut or 0) or 0) - (amount * cutPerBag))
  p.data.bags = math.max(0, (tonumber(p.data.bags or 0) or 0) - amount)
  p.data.coke_bagged = type(p.data.coke_bagged) == "table" and p.data.coke_bagged or {}
  p.data.coke_bagged[variant] = (tonumber(p.data.coke_bagged[variant] or 0) or 0) + amount
  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Bagged %d coke package(s)."):format(amount))
end)

RegisterNetEvent("azs1:coke:mix", function(variantKey)
  local src = source
  local p = getPlayer(src)
  variantKey = tostring(variantKey or "")
  local variants = (Config.Coke and Config.Coke.Variants) or {}
  local variant = variants[variantKey]
  if not variant then return notify(src, "Invalid coke variant.") end
  local pureKey = tostring((Config.Coke and Config.Coke.Bag and Config.Coke.Bag.DefaultVariant) or "pure_white")
  if variantKey == pureKey then return notify(src, "That is already the default bag.") end

  local cutterKey = tostring(variant.cutter or "")
  p.data.coke_bagged = type(p.data.coke_bagged) == "table" and p.data.coke_bagged or {}
  p.data.cutters = type(p.data.cutters) == "table" and p.data.cutters or {}
  if (tonumber(p.data.coke_bagged[pureKey] or 0) or 0) <= 0 then return notify(src, "You need a pure bag first.") end
  if cutterKey == "" or (tonumber(p.data.cutters[cutterKey] or 0) or 0) <= 0 then return notify(src, "You need the matching cutter.") end

  p.data.coke_bagged[pureKey] = math.max(0, (tonumber(p.data.coke_bagged[pureKey] or 0) or 0) - 1)
  p.data.cutters[cutterKey] = math.max(0, (tonumber(p.data.cutters[cutterKey] or 0) or 0) - 1)
  p.data.coke_bagged[variantKey] = (tonumber(p.data.coke_bagged[variantKey] or 0) or 0) + 1
  savePlayer(src)
  broadcastPlayer(src)
  notify(src, ("Mixed coke into %s."):format(getStrainLabel(variantKey)))
end)

RegisterNetEvent("azs1:corner:attempt", function(itemType, strainKey)
  local src = source
  local p = getPlayer(src)
  itemType = tostring(itemType or "")
  strainKey = tostring(strainKey or "")
  local allowed = (Config.CornerSelling and Config.CornerSelling.AllowedTypes) or {}
  if not allowed[itemType] then
    return TriggerClientEvent("azs1:corner:result", src, { ok = false, message = "That product cannot be sold on the corner." })
  end
  if inventoryCount(p, itemType, strainKey) <= 0 then
    return TriggerClientEvent("azs1:corner:result", src, { ok = false, message = "You do not have that product." })
  end

  local robberyChance = tonumber((Config.CornerSelling and Config.CornerSelling.RobberyChance) or 0.18) or 0.18
  if math.random() < robberyChance then
    return TriggerClientEvent("azs1:corner:result", src, { ok = true, robbery = true, itemType = itemType, strainKey = strainKey })
  end

  local each = getSellPrice(itemType, strainKey)
  local bmin = tonumber((Config.CornerSelling and Config.CornerSelling.BonusMin) or 1.05) or 1.05
  local bmax = tonumber((Config.CornerSelling and Config.CornerSelling.BonusMax) or 1.35) or 1.35
  if bmax < bmin then bmax = bmin end
  local mult = bmin + (math.random() * (bmax - bmin))
  local total = math.max(1, math.floor(each * mult))
  if not removeInventoryItem(p, itemType, strainKey, 1) then
    return TriggerClientEvent("azs1:corner:result", src, { ok = false, message = "The sale could not be completed." })
  end
  local paid = addSaleMoney(src, total, "az-schedule1:corner")
  if not paid then
    if itemType == "coke_bagged" then
      p.data.coke_bagged[strainKey] = (tonumber(p.data.coke_bagged[strainKey] or 0) or 0) + 1
    else
      p.data[itemType][strainKey] = (tonumber(p.data[itemType][strainKey] or 0) or 0) + 1
    end
    return TriggerClientEvent("azs1:corner:result", src, { ok = false, message = "Payment failed." })
  end
  savePlayer(src)
  broadcastPlayer(src)
  TriggerClientEvent("azs1:corner:result", src, {
    ok = true,
    robbery = false,
    total = total,
    itemType = itemType,
    strainKey = strainKey,
    label = getStrainLabel(strainKey)
  })
end)




RegisterNetEvent("azs1:player:requestSync", function()
  local src = source
  loadPlayer(src)
  TriggerClientEvent("azs1:world:sync", src, world)
  broadcastPlayer(src)
end)


RegisterNetEvent("azs1:player:request", function()
  local src = source
  loadPlayer(src)
  TriggerClientEvent("azs1:world:sync", src, world)
  broadcastPlayer(src)
end)


AddEventHandler("playerDropped", function()
  local src = source
  savePlayer(src)
  players[src] = nil
end)




local function lampNearPot(pot)
  local r = Config.World.LampRadius or 2.5
  for _, lamp in pairs(world.lamps) do
    local dx = (lamp.x - pot.x); local dy = (lamp.y - pot.y); local dz = (lamp.z - pot.z)
    local d = math.sqrt(dx*dx + dy*dy + dz*dz)
    if d <= r then return true end
  end
  return false
end

CreateThread(function()
  Wait(2000)
  while true do
    Wait((Config.World.TickSeconds or 10) * 1000)

    local changed = false
    for _, pot in pairs(world.pots) do
      if pot.strain and not pot.dead then
        pot.water = math.max(0.0, (pot.water or 0) - (Config.World.WaterDecayPerTick or 0.8))
        pot.fert  = math.max(0.0, (pot.fert or 0) - (Config.World.FertDecayPerTick  or 0.6))

        local waterFactor = math.min(1.0, (pot.water or 0) / 50.0)  
        local fertFactor  = math.min(1.0, (pot.fert  or 0) / 50.0)
        local mult = (0.15 + 0.85 * ((waterFactor + fertFactor) / 2.0)) 

        if lampNearPot(pot) then
          mult = mult * (Config.World.LampGrowthMultiplier or 1.35)
        end

        pot.growth = math.min(100.0, (pot.growth or 0) + (Config.World.BaseGrowthPerTick or 1.2) * mult)

        
        if (pot.water or 0) < (Config.World.DieIfWaterBelow or 2.0) then
          pot.belowTicks = (pot.belowTicks or 0) + 1
          if pot.belowTicks >= (Config.World.DieGraceTicks or 30) then
            pot.dead = true
          end
        else
          pot.belowTicks = 0
        end

        changed = true
      end
    end

    if changed then
      saveWorld()
      broadcastWorld()
    end
  end
end)



RegisterNetEvent("azs1:inventory:request", function()
  local src = source
  local p = getPlayer(src)
  broadcastPlayer(src)
end)



