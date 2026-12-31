-- This base-only dependency runs before GeoEvolution on first installation.
script.on_init(function()
  local s=game.surfaces[1]
  local e=assert(s.find_entities_filtered{type="unit-spawner",force="enemy",limit=1}[1])
  assert(not e.name:match("^geo%-"),"probe must run before migration")
  storage.p=e.position
  storage.name=e.name
  storage.other={}
  for _,surface in pairs(game.surfaces) do
    if surface.index~=1 then
      local x=surface.find_entities_filtered{type="unit-spawner",force="enemy",limit=1}[1]
      if x then
        storage.other={entity=x,name=x.name,initial=game.forces.enemy.get_evolution_factor(surface)}
        break
      end
    end
  end
  log("GEO legacy original "..storage.name.." other="..tostring(storage.other.name))
end)

local checked=false
script.on_event(defines.events.on_tick,function()
  if checked then return end
  checked=true
  local s=game.surfaces[1]
  local e=assert(s.find_entities_filtered{type="unit-spawner",position=storage.p,force="enemy",limit=1}[1])
  assert(e.name:match("^geo%-%d+%-(.+)$")==storage.name)
  if storage.id then assert(e.unit_number==storage.id) end
  local o=storage.other
  if o.entity then
    assert(o.entity.valid and o.entity.name==o.name)
    local evo=game.forces.enemy.get_evolution_factor(o.entity.surface)
    assert(evo>=o.initial)
    log("GEO off-world preserved "..o.initial.." -> "..evo)
  end
  log("GEO legacy PASS "..e.name.." reload="..tostring(storage.id~=nil))
  storage.id=e.unit_number
end)
