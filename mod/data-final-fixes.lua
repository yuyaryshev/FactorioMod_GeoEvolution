-- Adapted from matix2267's Enemy Distance Evolution 0.3.0 (LICENSE-EDE.txt).
local curve=require("curve")
local copies={}
local variants={}
for name,orig in pairs(data.raw["unit-spawner"]) do
  local family={}
  variants[name]=family
  for i=0,curve.steps do
    local evo=i/curve.steps
    local ret=table.deepcopy(orig)
    ret.name="geo-"..i.."-"..name
    ret.autoplace=nil
    ret.max_health=(orig.max_health or 10)*10^evo
    ret.localised_name={"",orig.localised_name or {"entity-name."..name}," · ",tostring(i*5).."%"}
    ret.factoriopedia_alternative=orig.factoriopedia_alternative or name
    for j,def in ipairs(orig.result_units) do
      local weight=curve.sample(def[2] or def.spawn_points,evo)
      ret.result_units[j]={def[1] or def.unit,{{0,weight},{1,weight}}}
    end
    local cd=orig.spawning_cooldown
    local ticks=cd[1]+(cd[2]-cd[1])*evo
    ret.spawning_cooldown={ticks,ticks}
    copies[#copies+1]=ret
    family[#family+1]=ret.name
  end
end
data:extend(copies)

-- Extend only filters which already target a source spawner.
local function extend_filter(list)
  if type(list)~="table" then return end
  for i=1,#list do
    for _,name in ipairs(variants[list[i]] or {}) do
      list[#list+1]=name
    end
  end
end

for _,kind in ipairs{"kill-achievement","dont-kill-manually-achievement"} do
  for _,achievement in pairs(data.raw[kind] or {}) do
    extend_filter(achievement.to_kill)
  end
end
for _,ammo in pairs(data.raw.ammo) do
  if ammo.ammo_type then extend_filter(ammo.ammo_type.target_filter) end
end
