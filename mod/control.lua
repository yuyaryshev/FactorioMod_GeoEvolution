-- Event coverage and replacement adapted from Enemy Distance Evolution (LICENSE-EDE.txt).
local curve=require("curve")
local events=defines.events

local function setting(key)
  return settings.global["geo-"..key].value
end

local function configure(surface)
  local api=remote.interfaces["space-exploration"]
  local zone=api and api.get_zone_from_surface_index and
    remote.call("space-exploration","get_zone_from_surface_index",{surface_index=surface.index})
  local radius=zone and zone.radius
  local start=surface.get_starting_area_radius()
  local b=setting("reference")
  if b==0 then
    local ore=(surface.map_gen_settings.autoplace_controls or {})["iron-ore"]
    b=(ore and math.abs((ore.frequency or 1)-1/3)<0.001 and ore.size==3) and 884 or 848
  end
  local radii=curve.radii(start,b,setting("target"),radius,setting("margin"))
  local resources={}
  for id in setting("resources"):gmatch("[^,%s]+") do
    local proto=prototypes.entity[id]
    if proto and proto.type=="resource" then resources[#resources+1]=id end
  end
  storage.config={radii=radii,difficulty=setting("difficulty"),resources=resources,
    bonus=#resources>0 and setting("bonus") or 0,range=setting("range")}
  log("GeoEvolution R="..tostring(radius).." S/B/M/P="..table.concat(radii,"/")..
    " requested S/B="..start.."/"..b.." difficulty="..storage.config.difficulty)
end

local function local_level(surface,p)
  local cfg=storage.config
  local base=curve.percent(math.sqrt(p.x*p.x+p.y*p.y),cfg.radii,cfg.difficulty)
  local bonus=0
  if cfg.bonus>0 and surface.count_entities_filtered{
      name=cfg.resources,position=p,radius=cfg.range,limit=1}>0 then
    bonus=cfg.bonus
  end
  return curve.level(base,bonus)
end

local function replace(e)
  if not e.valid or e.type~="unit-spawner" or e.surface.index~=1 or e.force.name~="enemy" then return end
  local surface,p=e.surface,e.position
  local original=e.name:match("^geo%-%d+%-(.+)$") or e.name
  local name="geo-"..local_level(surface,p).."-"..original
  if name==e.name or not prototypes.entity[name] then return end
  local fraction=e.get_health_ratio()
  local new=surface.create_entity{name=name,position=p,force=e.force,quality=e.quality,
    direction=e.direction,create_build_effect_smoke=false}
  if not new then
    log("GeoEvolution: unable to create "..name.." at "..p.x..","..p.y)
    return
  end
  new.health=new.max_health*fraction
  new.destructible=e.destructible
  e.destroy()
  script.raise_script_built{entity=new}
end

local function scan(surface,area)
  for _,e in pairs(surface.find_entities_filtered{area=area,type="unit-spawner",force="enemy"}) do
    replace(e)
  end
end

-- MapSettings.enemy_evolution is shared. Clear only the enemy counters on Nauvis.
local function freeze(surface)
  local enemy=game.forces.enemy
  if enemy.get_evolution_factor(surface)~=0 then
    enemy.set_evolution_factor(0,surface)
  end
  if enemy.get_evolution_factor_by_time(surface)~=0 then enemy.set_evolution_factor_by_time(0,surface) end
  if enemy.get_evolution_factor_by_pollution(surface)~=0 then enemy.set_evolution_factor_by_pollution(0,surface) end
  if enemy.get_evolution_factor_by_killing_spawners(surface)~=0 then
    enemy.set_evolution_factor_by_killing_spawners(0,surface)
  end
end

local function refresh()
  local surface=game.surfaces[1]
  configure(surface)
  freeze(surface)
  scan(surface)
end

script.on_init(refresh)
script.on_configuration_changed(refresh)
script.on_event(events.on_runtime_mod_setting_changed,function(event)
  if event.setting:match("^geo%-") then refresh() end
end)

script.on_event(events.on_chunk_generated,function(event)
  if event.surface.index~=1 or not storage.config then return end
  local area=event.area
  local cfg=storage.config
  if cfg.bonus>0 and event.surface.count_entities_filtered{area=area,name=cfg.resources,limit=1}>0 then
    local a,b=area.left_top,area.right_bottom
    area={{a.x-cfg.range,a.y-cfg.range},{b.x+cfg.range,b.y+cfg.range}}
  end
  scan(event.surface,area)
end)

local function created(event)
  if storage.config then replace(event.entity) end
end
script.on_event(events.script_raised_built,created,{{filter="type",type="unit-spawner"}})
script.on_event(events.on_trigger_created_entity,created)
script.on_event(events.on_biter_base_built,function(event)
  local e=event.entity
  if e.valid and e.surface.index==1 and e.type=="unit-spawner" then
    -- Let the engine finish the migration and other listeners inspect the original first.
    storage.pending=storage.pending or {}
    table.insert(storage.pending,e)
  end
end)

script.on_event(events.on_tick,function()
  freeze(game.surfaces[1])
  local list=storage.pending
  if list then
    storage.pending=nil
    for _,e in ipairs(list) do replace(e) end
  end
end)
