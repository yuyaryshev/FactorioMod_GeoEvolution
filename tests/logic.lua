local c=dofile("mod/curve.lua")
local expected={easy={0,30,60,100},medium={20,50,100,100},hard={40,70,90,100}}
for _,b in ipairs{654,669,848,884,1049,1055} do
  local r=c.radii(150,b,2400)
  assert(r[2]==b and r[4]==7200)
  for key,ys in pairs(expected) do
    for i,d in ipairs(r) do
      assert(c.percent(d,r,key)==ys[i])
      assert(c.level(ys[i],0)*5==ys[i])
    end
    local prev=ys[1]
    for d=0,7300 do
      local v=c.percent(d,r,key)
      assert(v>=prev and v<=100)
      prev=v
    end
  end
end
for _,R in ipairs{300,5600,10000} do
  for _,x in ipairs{20,80} do
    local r=c.radii(150,848,2400,R,x)
    assert(r[1]<r[2] and r[2]<r[3] and r[4]==3*r[3])
    assert(math.abs(r[4]-R*(1-x/100))<1e-8)
    for k in pairs(expected) do assert(c.percent(R,r,k)==100) end
  end
end
assert(c.level(52.49,0)==10 and c.level(52.5,0)==11 and c.level(90,25)==20)
local p={{0.2,0},{evolution_factor=0.6,spawn_weight=0.3},{0.7,0.1}}
assert(c.sample(p,0)==0 and math.abs(c.sample(p,0.4)-0.15)<1e-8)
assert(c.sample(p,0.6)==0.3 and c.sample(p,1)==0.1)
