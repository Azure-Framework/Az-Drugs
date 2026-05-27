Config = {}




Config.Debug = true


Config.UseNui = true



Config.UseDuiForMixingStation = true
Config.DuiSize = { w = 1024, h = 768 }






Config.MoneySystem = 'az-framework'


Config.Storage = "mysql"
Config.OxMySQL = "oxmysql"



Config.AzEcon = {
  ExportName = 'az-econ',
  RemoveMoneyFn = 'removeMoney',
  AddMoneyFn    = 'addMoney'
}

Config.AzFramework = {
  ExportName = 'Az-Framework',
  MoneyTable = 'econ_user_money',
  GetPlayerMoneyFn = 'GetPlayerMoney',
  AddMoneyFn = 'addMoney',
  RemoveMoneyFn = 'deductMoney',
  GetPlayerCharacterFn = 'GetPlayerCharacter',
  GetDiscordIdFn = 'getDiscordID'
}




Config.Shop = {
  label = "Seed & Supply Shop",
  coords = vec3(222.68, -806.08, 30.61), 
  heading = 0.0,
  blip = { enabled = true, sprite = 496, color = 2, scale = 0.8 }
}

Config.GrowRoom = {
  label = "Grow Room",
  
  
  spots = {
    { id=1, coords=vec3(214.10, -810.42, 30.73), heading=0.0 },
    { id=2, coords=vec3(215.10, -810.42, 30.73), heading=0.0 },
    { id=3, coords=vec3(216.10, -810.42, 30.73), heading=0.0 },
    { id=4, coords=vec3(214.10, -809.20, 30.73), heading=180.0 },
    { id=5, coords=vec3(215.10, -809.20, 30.73), heading=180.0 },
    { id=6, coords=vec3(216.10, -809.20, 30.73), heading=180.0 },
  }
}

Config.BaggingStation = {
  label = "Bagging Station",
  coords = vec3(219.06, -807.32, 30.73),
  heading = 90.0
}

Config.MixingStation = {
  label = "Mixing Station",
  coords = vec3(218.10, -806.10, 30.73),
  heading = 0.0,
  duiDraw = {
    enabled = true,
    offset = vec3(0.0, 0.0, 1.15),
    scale = 0.12 
  }
}




Config.ShopItems = {
  
  ["pot"] = { label = "Plant Pot", desc = "Place a pot, add dirt, then plant seeds.", price = 40 },
  ["lamp"] = { label = "LED Grow Lamp", desc = "Place near pots to boost growth.", price = 150 },
  ["bag_table"] = { label = "Bagging Table", desc = "Place a table for 3D bagging.", price = 200 },
  ["trimmers"] = { label = "Trimmers", desc = "Required to trim plants (not consumed).", price = 80 },
  ["watering_can"] = { label = "Watering Can", desc = "Required to water plants (not consumed).", price = 60 },

  ["water_jug"]    = { label = "Water Jug", desc = "Consumable water source (1 use).", price = 8 },
  
  ["dirt"] = { label = "Bag of Dirt", desc = "Fill pots before planting.", price = 10 },
  ["fertilizer"] = { label = "Fertilizer", desc = "Fertilize plants (+25).", price = 35 },
  ["empty_bag"] = { label = "Empty Baggies (x10)", desc = "Used to bag buds.", price = 75, amount = 10 },

  
  ["seed:og_kush"]     = { label = "OG Kush Seeds",     desc = "Seed packet.", price = 50 },
  ["seed:blue_dream"]  = { label = "Blue Dream Seeds",  desc = "Seed packet.", price = 60 },
  ["seed:sour_diesel"] = { label = "Sour Diesel Seeds", desc = "Seed packet.", price = 65 },

  
  ["mixer:coke"]   = { label = "Coke Mixer",   desc = "Mixer ingredient.", price = 90 },
  ["mixer:energy"] = { label = "Energy Mixer", desc = "Mixer ingredient.", price = 90 },
  ["mixer:syrup"]  = { label = "Syrup Mixer",  desc = "Mixer ingredient.", price = 90 },
}







Config.SellPrices = {
  buds = {
    default = 55,
    og_kush = 60,
    blue_dream = 68,
    sour_diesel = 74,
  },
  bagged = {
    default = 135,
    og_kush = 145,
    blue_dream = 155,
    sour_diesel = 165,
  }
}




Config.Strains = {
  og_kush = {
    label = "OG Kush",
    baseYield = 6,           
    growMinutes = 45,        
    effects = {"Calming"}
  },
  blue_dream = {
    label = "Blue Dream",
    baseYield = 7,
    growMinutes = 55,
    effects = {"Refreshing"}
  },
  sour_diesel = {
    label = "Sour Diesel",
    baseYield = 8,
    growMinutes = 60,
    effects = {"Energizing"}
  }
}


Config.CareDrain = {
  water = 1.0,  
  trim  = 0.4   
}



Config.CareImpact = {
  minMultiplier = 0.25,  
  yieldPenaltyAtZero = 0.45 
}


Config.HarvestAt = 100.0


Config.PlantModels = {
  empty = `prop_pot_plant_02a`, 
  stage1 = `bkr_prop_weed_01_small_01c`,
  stage2 = `bkr_prop_weed_01_med_01b`,
  stage3 = `bkr_prop_weed_lrg_01b`,
}





Config.MixRecipes = {
  
  
  { inStrain='og_kush', mixer='coke', outKey='californian_cookies', outLabel='Californian Cookies', effects={"Refreshing","Energizing"}, yield=1 },

  
  { inStrain='blue_dream', mixer='energy', outKey='neon_breeze', outLabel='Neon Breeze', effects={"Refreshing","Energizing"}, yield=1 },

  
  { inStrain='sour_diesel', mixer='syrup', outKey='purple_drift', outLabel='Purple Drift', effects={"Calming","Refreshing"}, yield=1 },
}


Config.MixedStrainsPlantable = true
Config.MixedSeedYield = 1 




Config.InteractKey = 38 
Config.DrawDistance = 18.0
Config.InteractDistance = 1.8


Config.Text = {
  shop = "[E] Open Shop",
  plant = "[E] Plant / Care",
  bag = "[E] Bag Product",
  mix = "[E] Mix Strains",
}






Config.UseWorldPlacement = false

Config.World = {
  
  
  MaxPotsPerPlayer = 20,
  MaxLampsPerPlayer = 10,
  MaxBagTablesPerPlayer = 10,

  
  TickSeconds = 10,

  
  WaterDecayPerTick = 0.8,
  FertDecayPerTick  = 0.6,

  
  BaseGrowthPerTick = 1.2,

  
  LampRadius = 2.5,
  LampGrowthMultiplier = 1.35,

  
  DieIfWaterBelow = 2.0,       
  DieGraceTicks   = 30,        
}

Config.Props = {
  pot = "prop_bucket_02a",       
  dirt = "prop_cs_sack_01",      
  seedBag = "prop_weed_bottle",  
  fertBottle = "prop_feed_sack_01",
  waterBottle = "prop_wateringcan",
  secateurs = "prop_cs_scissors",
  growLamp = "bzzz_world_of_lamps_purple",
  bagTable = "prop_table_03",
  weedBud = {                     
    "bkr_prop_weed_bud_01b",
    "bkr_prop_weed_dry_01a"
  },
  weedBagEmpty = {                
    "bkr_prop_weed_bag_01a",
    "prop_meth_bag_01"
  },
  weedBag = {                     
    "bkr_prop_weed_bag_01a",
    "prop_meth_bag_01"
  },
}



Config.Place = {
  ConfirmKey = 38, 
  CancelKey  = 194, 
  RotateLeftKey  = 174, 
  RotateRightKey = 175, 
  RotateStep = 5.0,
  MaxDistance = 3.0,
}


Config.PlantUI = {
  UseSidebar = true
}


Config.Cameras = {
  Plant = {
    Side = 0.42,   
    Back = 0.98,   
    Up   = 0.62,   
    Fov  = 90.0,
    LookZ = 0.24,  
  },
  Bagging = {
  Back = 1.00,
  Up = 0.90,
  Side = 0.00,
  LookFwd = 0.12,
  LookZ = 0.02,
  Fov = 62.0,
  }
}

Config.Bagging = {
  PickDist = 0.13,
  ActiveDropDist = 0.15,
  HoldLift = 0.08,
  OutputMax = 6,
  PlaneZAdd = 0.02,

  EmptyModel = {"bkr_prop_weed_bag_01a", "prop_meth_bag_01"},
  FilledModel = {"bkr_prop_weed_bag_01a", "prop_meth_bag_01"},
  BudModel = {"bkr_prop_weed_bud_01b", "bkr_prop_weed_dry_01a"},

  
  ActiveBagLift = 0.055,
  ActiveBagPitch = 89.0,
  ActiveBagRoll = 0.0,
  
  LocalPickRadius = 0.11,
  BudLocalPickRadius = 0.125,
  BagLocalPickRadius = 0.085,
  ActiveBagLocalPickRadius = 0.08,

  ScreenPickRadius = 0.08,
  BudScreenPickRadius = 0.14,
  BagScreenPickRadius = 0.07,
  ActiveBagScreenPickRadius = 0.065,
  ScreenPickBudBias = -0.020,
  
  LockActiveBag = true,

  
  CombineDist = 0.115,
  ActiveBagHeadingOffset = 90.0,
  ActiveBagInsertLift = 0.08,
  ActiveBagInsertForward = 0.01,
  InsertAnimMs = 180,

  
  EmptyBagPitch = 0.0,
  EmptyBagRoll = 0.0,
  FilledBagPitch = 0.0,
  FilledBagRoll = 0.0,
  BudPitch = 0.0,
  BudRoll = 0.0,
}






Config.PlantInteract = {
  
  
  
  DragAndDropTools = tryResolveHouseDoorCoords_DB_ONLY,

  
  
  AutoActions = true,

  
  DurationMs = {
    dirt   = 1400,
    seed   = 1100,
    water  = 1200,
    fert   = 1200,
    trim   = 900,
    harvest= 1100,
  },

  
  AutoDelta = {
    water = 25.0,
    fert  = 25.0,
  },

  
  
  AutoPropOffset = { x = 0.08, y = -0.22, z = 0.58 },
}



Config.Keys = {
  OpenInventory = 47, 
}

Config.Text = Config.Text or {}
Config.Text.inventory = "Open Inventory"



Config.Storage = "mysql"


Config.OxMySQL = "oxmysql"



Config.Debug = true




Config.ToolTiltAxis = {
  dirt = "x",
  seed = "x",
  water = "y",
  fert = "x",
  trim = "x"
}



Config.ToolPourOffsets = {
  dirt = vector3(0.22, 0.00, 0.18),
  seed = vector3(0.18, 0.00, 0.10),
  water = vector3(0.33, 0.00, 0.12),
  fert = vector3(0.12, 0.00, 0.10),
  trim = vector3(0.10, 0.00, 0.05)
}


Config.ToolYawOffset = {
  water = 0.0,
  fert  = 0.0
}






Config.WorldPickup = Config.WorldPickup or {
  Key = 47, 
  AllowPlantedPots = false,
  ReturnDirtOnPotPickup = true,
}

Config.CornerSelling = Config.CornerSelling or {
  Enabled = true,
  Key = 38,          
  ToggleCommand = "cornersell",
  ToggleKey = 74,    
  Radius = 2.2,
  CooldownMs = 2500,
  DealTimeMs = 4000,
  BreakDistance = 3.2,
  BonusMin = 1.05,
  BonusMax = 1.35,
  RobberyChance = 0.18,
  NotifyCopsChance = 0.12,
  AllowBuds = false,
  AllowedTypes = { bagged = true, coke_bagged = true },
  PlayerAnim = { dict = "mp_common", name = "givetake1_a", flag = 49 },
  BuyerAnim = { dict = "mp_common", name = "givetake1_b", flag = 49 }
}

Config.Coke = Config.Coke or {
  Process = {
    LeafPerBatch = 3,
    OutputCut = 2,
    Supplies = { acetone = 1, kerosene = 1, lime = 1 }
  },
  Bag = {
    CutPerBag = 1,
    DefaultVariant = "pure_white"
  },
  Variants = {
    pure_white  = { label = "Pure White", price = 240 },
    fishscale   = { label = "Fishscale", price = 280, cutter = "vitamin" },
    party_dust  = { label = "Party Dust", price = 255, cutter = "energy" },
    snow_fall   = { label = "Snow Fall", price = 265, cutter = "creatine" },
    redline     = { label = "Redline", price = 250, cutter = "soda" },
    blue_line   = { label = "Blue Line", price = 270, cutter = "mint" },
    hard_charge = { label = "Hard Charge", price = 260, cutter = "berry" },
  }
}

Config.Text = Config.Text or {}
Config.Text.pickup = Config.Text.pickup or "[G] Pick Up"
Config.Text.corner = Config.Text.corner or "[E] Offer Product"
Config.Text.cornerStop = Config.Text.cornerStop or "[H] Stop Corner Selling"

Config.Props = Config.Props or {}
Config.Props.bagTableZOffset = tonumber(Config.Props.bagTableZOffset or -0.03) or -0.03

Config.PlantInteract = Config.PlantInteract or {}
if type(Config.PlantInteract.DragAndDropTools) ~= "boolean" then
  Config.PlantInteract.DragAndDropTools = true
end

Config.ShopItems = Config.ShopItems or {}
Config.SellPrices = Config.SellPrices or {}
Config.Strains = Config.Strains or {}

local _weedBases = {
  { key="og_kush",      label="OG Kush",      yield=6, grow=45, effects={"Calming"} },
  { key="blue_dream",   label="Blue Dream",   yield=7, grow=55, effects={"Refreshing"} },
  { key="sour_diesel",  label="Sour Diesel",  yield=8, grow=60, effects={"Energizing"} },
  { key="gelato_41",    label="Gelato 41",    yield=7, grow=58, effects={"Balanced"} },
  { key="wedding_cake", label="Wedding Cake", yield=8, grow=62, effects={"Calming","Happy"} },
  { key="runtz",        label="Runtz",        yield=7, grow=57, effects={"Balanced","Sweet"} },
  { key="zkittlez",     label="Zkittlez",     yield=7, grow=59, effects={"Relaxing","Sweet"} },
}
local _cocaBases = {
  { key="coca_classic", label="Coca Classic", yield=5, grow=54, effects={"Stimulant"}, category="coca" },
  { key="coca_red",     label="Coca Roja",    yield=6, grow=58, effects={"Stimulant"}, category="coca" },
  { key="coca_andean",  label="Coca Andean",  yield=7, grow=62, effects={"Stimulant"}, category="coca" },
}
local _mixers = {
  coke   = { label="Coke",   fx={"Refreshing","Energizing"} },
  energy = { label="Energy", fx={"Refreshing","Energizing"} },
  syrup  = { label="Syrup",  fx={"Calming","Sweet"} },
  haze   = { label="Haze",   fx={"Uplifting","Airy"} },
  cream  = { label="Cream",  fx={"Calming","Smooth"} },
  citrus = { label="Citrus", fx={"Bright","Refreshing"} },
  berry  = { label="Berry",  fx={"Sweet","Relaxing"} },
  mint   = { label="Mint",   fx={"Cool","Refreshing"} },
}

local function _s1_seed_price(base)
  return math.max(50, math.floor((base.grow or 55) + (base.yield or 6) * 3))
end

for _, s in ipairs(_weedBases) do
  Config.Strains[s.key] = Config.Strains[s.key] or {
    label = s.label,
    baseYield = s.yield,
    growMinutes = s.grow,
    effects = s.effects,
    category = "weed"
  }
  Config.ShopItems["seed:" .. s.key] = Config.ShopItems["seed:" .. s.key] or {
    label = ("%s Seeds"):format(s.label),
    desc = "Seed packet.",
    price = _s1_seed_price(s)
  }
end

for _, s in ipairs(_cocaBases) do
  Config.Strains[s.key] = Config.Strains[s.key] or {
    label = s.label,
    baseYield = s.yield,
    growMinutes = s.grow,
    effects = s.effects,
    category = s.category
  }
  Config.ShopItems["seed:" .. s.key] = Config.ShopItems["seed:" .. s.key] or {
    label = ("%s Seeds"):format(s.label),
    desc = "Coca starter packet.",
    price = _s1_seed_price(s) + 20
  }
end

Config.MixedStrainsPlantable = true
Config.MixedSeedYield = tonumber(Config.MixedSeedYield or 1) or 1
Config.MixRecipes = {}
for _, s in ipairs(_weedBases) do
  Config.MixRecipes[s.key] = Config.MixRecipes[s.key] or {}
  for mixerKey, mixer in pairs(_mixers) do
    local outKey = ("%s_%s"):format(s.key, mixerKey)
    local outLabel = ("%s %s"):format(mixer.label, s.label)
    Config.Strains[outKey] = Config.Strains[outKey] or {
      label = outLabel,
      baseYield = math.max(6, (s.yield or 6) + 1),
      growMinutes = math.max(48, (s.grow or 55) + 4),
      effects = mixer.fx,
      mixed = true,
      category = "weed"
    }
    Config.MixRecipes[s.key][mixerKey] = {
      outStrain = outKey,
      outBuds = 2,
      bonusSeeds = Config.MixedSeedYield or 1
    }
  end
end

Config.ShopItems["supply:acetone"]  = Config.ShopItems["supply:acetone"] or { label="Acetone", desc="Required for coke processing.", price=35 }
Config.ShopItems["supply:kerosene"] = Config.ShopItems["supply:kerosene"] or { label="Kerosene", desc="Required for coke processing.", price=30 }
Config.ShopItems["supply:lime"]     = Config.ShopItems["supply:lime"] or { label="Lime", desc="Required for coke processing.", price=20 }
Config.ShopItems["cutter:energy"]   = Config.ShopItems["cutter:energy"] or { label="Energy Cutter", desc="Turns pure bags into party cuts.", price=45 }
Config.ShopItems["cutter:soda"]     = Config.ShopItems["cutter:soda"] or { label="Soda Cutter", desc="Turns pure bags into heavier cuts.", price=35 }
Config.ShopItems["cutter:vitamin"]  = Config.ShopItems["cutter:vitamin"] or { label="Vitamin Cutter", desc="Premium cutter for fishscale.", price=55 }
Config.ShopItems["cutter:creatine"] = Config.ShopItems["cutter:creatine"] or { label="Creatine Cutter", desc="Turns pure bags into dense cuts.", price=40 }
Config.ShopItems["cutter:mint"]     = Config.ShopItems["cutter:mint"] or { label="Mint Cutter", desc="Turns pure bags into cool cuts.", price=38 }
Config.ShopItems["cutter:berry"]    = Config.ShopItems["cutter:berry"] or { label="Berry Cutter", desc="Turns pure bags into sweet cuts.", price=38 }

Config.SellPrices.buds = Config.SellPrices.buds or {}
Config.SellPrices.bagged = Config.SellPrices.bagged or {}
Config.SellPrices.coke_bagged = Config.SellPrices.coke_bagged or {}
Config.SellPrices.coke_cut = Config.SellPrices.coke_cut or { default = 80 }

for _, s in ipairs(_weedBases) do
  local baseVal = tonumber(Config.SellPrices.bagged[s.key] or 0) or math.floor(((Config.Strains[s.key].baseYield or 6) * 18) + 40)
  Config.SellPrices.bagged[s.key] = math.max(baseVal, 135)
  Config.SellPrices.buds[s.key] = tonumber(Config.SellPrices.buds[s.key] or 0) or math.max(55, math.floor(baseVal * 0.42))
  for mixerKey, _ in pairs(_mixers) do
    local outKey = ("%s_%s"):format(s.key, mixerKey)
    Config.SellPrices.bagged[outKey] = Config.SellPrices.bagged[outKey] or math.max(baseVal + 18, 155)
    Config.SellPrices.buds[outKey] = Config.SellPrices.buds[outKey] or math.max(65, math.floor((Config.SellPrices.bagged[outKey] or 155) * 0.45))
  end
end

for key, info in pairs(Config.Coke.Variants) do
  Config.SellPrices.coke_bagged[key] = tonumber(Config.SellPrices.coke_bagged[key] or 0) or tonumber(info.price or 240) or 240
end

