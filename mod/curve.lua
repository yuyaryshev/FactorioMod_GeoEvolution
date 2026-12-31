local C = {steps=20, levels={
  easy={0,30,60,100}, medium={20,50,100,100}, hard={40,70,90,100}
}}

function C.radii(s,b,m,r,margin)
  if r then m=r*(1-margin/100)/3 end
  -- Keep the physical cap and P=3M in a compressed system.
  if s>=m then s=m/3 end
  if b<=s or b>=m then b=(s+m)/2 end
  return {s,b,m,3*m}
end

function C.percent(d, radii, difficulty)
  local y=C.levels[difficulty]
  if d<=radii[1] then return y[1] end
  for i=2,4 do
    if d<=radii[i] then
      local t=(d-radii[i-1])/(radii[i]-radii[i-1])
      return y[i-1]+(y[i]-y[i-1])*t*t*(3-2*t)
    end
  end
  return 100
end

function C.level(percent,bonus)
  return math.min(C.steps,math.floor((percent+bonus)*C.steps/100+0.5))
end

-- The engine accepts tuple and named forms. Keep the last weight beyond its point.
function C.sample(points,evo)
  local x,y
  for _,point in ipairs(points) do
    local t=point[1] or point.evolution_factor
    local w=point[2] or point.spawn_weight
    if evo<t then
      if not x then return 0 end
      return y+(w-y)*(evo-x)/(t-x)
    end
    x,y=t,w
  end
  return y or 0
end

return C
