-- Synthetic unit curves only. No world or population simulation.
package.path="mod/?.lua;"..package.path
function table.deepcopy(value)
  if type(value)~="table" then return value end
  local out={}
  for k,v in pairs(value) do out[k]=table.deepcopy(v) end
  return out
end

local function prototype(name,scale)
  return {name=name,max_health=100,autoplace={},spawning_cooldown={400,200},
    result_units={{"one",{{0,0},{1,scale}}},
      {unit="two",spawn_points={{evolution_factor=0,spawn_weight=2},{0.8,1}}}}}
end
local original={alpha=prototype("alpha",1),beta=prototype("beta",0.5)}
data={raw={["unit-spawner"]=original,ammo={example={ammo_type={target_filter={"alpha"}}}}}}
local added={}
function data:extend(list)
  for _,proto in ipairs(list) do added[proto.name]=proto end
end
dofile("mod/data-final-fixes.lua")
for name,scale in pairs{alpha=1,beta=0.5} do
  for i=0,20 do
    local p=assert(added["geo-"..i.."-"..name])
    local e=i/20
    assert(not p.autoplace and p.factoriopedia_alternative==name)
    assert(p.spawning_cooldown[1]==400-200*e and p.spawning_cooldown[2]==400-200*e)
    for j,weight in ipairs{scale*e,2-math.min(e/0.8,1)} do
      local points=p.result_units[j][2]
      assert(points[1][1]==0 and points[2][1]==1)
      assert(math.abs(points[1][2]-weight)<1e-9 and points[1][2]==points[2][2])
    end
  end
  assert(original[name].autoplace and original[name].result_units[2].unit=="two")
end
assert(data.raw.ammo.example.ammo_type.target_filter[22]=="geo-20-alpha")
