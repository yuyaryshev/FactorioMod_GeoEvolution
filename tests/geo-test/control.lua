-- Disposable base-only scenario. Verify identity and state, never sample populations.
local function nest(s,x)
  local p={x+0.5,0.5}
  s.create_entity{name="biter-spawner",position=p,force="enemy",raise_built=true}
  return s.find_entities_filtered{position=p,type="unit-spawner"}[1]
end
local function at(x)
  return game.surfaces[1].find_entities_filtered{position={x+0.5,0.5},type="unit-spawner"}[1]
end
local function change(k,v)
  remote.call("geo-test-writer","set",k,v)
end
local function check_zero(s)
  local f=game.forces.enemy
  assert(f.get_evolution_factor(s)==0,"factor")
  assert(f.get_evolution_factor_by_time(s)==0,"time")
  assert(f.get_evolution_factor_by_pollution(s)==0,"pollution")
  assert(f.get_evolution_factor_by_killing_spawners(s)==0,"kill")
end

script.on_event(defines.events.on_biter_base_built,function(event)
  if event.entity.valid and event.entity.type=="unit-spawner" then
    storage.expansion=event.entity.position
  end
end)
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  local s,f=game.surfaces[1],game.forces.enemy
  if t==1 then
    local other=game.create_surface("geo-other",{seed=111})
    storage.other=other
    s.request_to_generate_chunks({2400,0},1)
    s.request_to_generate_chunks({848,0},1)
    s.force_generate_chunk_requests()
    -- The first unmodified, freshly generated area with a spawner must use a local prototype.
    local generated=s.find_entities_filtered{area={{2352,-32},{2448,64}},type="unit-spawner",limit=1}[1]
    if not generated then
      s.request_to_generate_chunks({2400,0},5)
      s.force_generate_chunk_requests()
      generated=s.find_entities_filtered{area={{2240,-160},{2560,160}},type="unit-spawner",limit=1}[1]
    end
    assert(generated and generated.name:match("^geo%-"),"fresh chunk")
    log("GEO fresh chunk PASS")
    storage.outside=nest(other,0)
    assert(storage.outside.name=="biter-spawner")
    f.set_evolution_factor(0.25,other)
    assert(nest(s,0).name=="geo-4-biter-spawner")
    assert(nest(s,848).name=="geo-10-biter-spawner")
    assert(nest(s,2400).name=="geo-20-biter-spawner")
    assert(at(0).name=="geo-4-biter-spawner")
    log("GEO simultaneous S/B/M medium OK M HP="..at(2400).max_health)
    assert(game.map_settings.enemy_evolution.enabled)
    for _,planet in pairs{s,other} do
      planet.pollute({0,0},100000)
      nest(planet,40).die(game.forces.player)
    end
    f.set_evolution_factor(0.8,s)
    f.set_evolution_factor_by_time(0.2,s)
    f.set_evolution_factor_by_pollution(0.3,s)
    f.set_evolution_factor_by_killing_spawners(0.3,s)
  elseif t==2 then
    check_zero(s)
    assert(at(0).name=="geo-4-biter-spawner" and at(2400).name=="geo-20-biter-spawner")
    if remote.interfaces["geo-test-writer"] then change("difficulty","easy") end
  elseif t==3 and remote.interfaces["geo-test-writer"] then
    assert(at(0).name=="geo-0-biter-spawner" and at(848).name=="geo-6-biter-spawner")
    assert(at(2400).name=="geo-12-biter-spawner")
    change("difficulty","hard")
  elseif t==4 and remote.interfaces["geo-test-writer"] then
    assert(at(0).name=="geo-8-biter-spawner" and at(848).name=="geo-14-biter-spawner")
    assert(at(2400).name=="geo-18-biter-spawner")
    log("GEO hard M HP="..at(2400).max_health)
    assert(s.create_entity{name="iron-ore",position={8.5,0.5},amount=12345})
    change("bonus",15)
  elseif t==5 then
    if remote.interfaces["geo-test-writer"] then
      assert(at(0).name=="geo-11-biter-spawner")
      change("bonus",0)
      change("difficulty","medium")
      log("GEO settings PASS")
    end
    local tiles={}
    for x=52,106 do
      for y=40,88 do tiles[#tiles+1]={name="grass-1",position={x,y}} end
    end
    s.set_tiles(tiles)
    game.map_settings.enemy_expansion.build_base_unit_dispatch_cooldown=30
    local group=s.create_unit_group{position={68,64},force="enemy"}
    for i=1,16 do
      local unit=s.create_entity{name="small-biter",position={66+i%4,60+math.floor(i/4)},force="enemy"}
      group.add_member(unit)
    end
    group.set_command{type=defines.command.build_base,destination={88,64},distraction=defines.distraction.none}
    group.start_moving()
  elseif t>5 then
    check_zero(s)
    if storage.expansion and not storage.verified then
      local e=s.find_entities_filtered{position=storage.expansion,type="unit-spawner"}[1]
      if e and e.name:match("^geo%-") then
        storage.verified=true
        log("GEO expansion OK")
      end
    end
    if t==3600 then
      local o=storage.other
      assert(storage.outside.valid and storage.outside.name=="biter-spawner")
      log("GEO other "..f.get_evolution_factor(o).." time "..f.get_evolution_factor_by_time(o)..
        " pollution "..f.get_evolution_factor_by_pollution(o).." kill "..f.get_evolution_factor_by_killing_spawners(o))
      assert(f.get_evolution_factor(o)>0.25 and f.get_evolution_factor_by_time(o)>0)
      assert(f.get_evolution_factor_by_pollution(o)>0 and f.get_evolution_factor_by_killing_spawners(o)>0)
      assert(storage.verified,"expansion missing")
      log("GEO PASS")
    end
  end
end)
