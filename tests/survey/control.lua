-- Test-only. Complete concentric discs. Never loaded by GeoEvolution.
local need={["iron-ore"]=3,["copper-ore"]=3,coal=3,stone=2,["uranium-ore"]=1,["crude-oil"]=1}
local function patches(surface, name, radius)
  local oil=name=="crude-oil"
  local gap=oil and 16 or 1
  local grid={}
  for _,e in pairs(surface.find_entities_filtered{name=name,position={0,0},radius=radius}) do
    local p=e.position
    local x,y=math.floor(p.x),math.floor(p.y)
    grid[x]=grid[x] or {}
    grid[x][y]={x=x,y=y,d=p.x*p.x+p.y*p.y,a=e.amount}
  end
  local result={}
  for _,row in pairs(grid) do
    for _,root in pairs(row) do
      if not root.done then
        local q={root}
        root.done=true
        local i,total,closest,far=1,0,root,0
        while i<=#q do
          local v=q[i]
          i=i+1
          total=total+v.a
          if v.d<closest.d then closest=v end
          far=math.max(far,v.d)
          for dx=-gap,gap do
            local r=grid[v.x+dx]
            if r then
              for dy=-gap,gap do
                local n=r[v.y+dy]
                if n and not n.done and (not oil or dx*dx+dy*dy<=gap*gap) then
                  n.done=true
                  q[#q+1]=n
                end
              end
            end
          end
        end
        result[#result+1]={d=math.sqrt(closest.d),x=closest.x,y=closest.y,
          amount=total,n=#q,complete=math.sqrt(far)<radius-gap-1}
      end
    end
  end
  table.sort(result,function(a,b) return a.d<b.d end)
  return result
end

script.on_init(function()
  local s=game.surfaces[1]
  local gen=s.map_gen_settings
  local freq=gen.autoplace_controls["iron-ore"].frequency
  local label=(freq<0.5 and "rail-world" or "default").."-"..gen.seed
  for radius=640,3200,320 do
    local k=math.ceil(radius/32)
    for x=-k,k-1 do
      for y=-k,k-1 do
        local cx,cy=x*32+16,y*32+16
        if cx*cx+cy*cy<=(radius+24)^2 and not s.is_chunk_generated{x,y} then
          s.request_to_generate_chunks({cx,cy},0)
        end
      end
    end
    s.force_generate_chunk_requests()
    local data={seed=gen.seed,frequency=freq,size=gen.autoplace_controls["iron-ore"].size,
      S=s.get_starting_area_radius(),radius=radius,patches={}}
    local ok=true
    for name,count in pairs(need) do
      local list=patches(s,name,radius)
      data.patches[name]=list
      local left=count
      for i,p in ipairs(list) do
        if not p.complete then break end
        if (count==3 and i==1) or (name=="crude-oil" and p.n>=5)
          or (name~="crude-oil" and p.amount>1000000) then left=left-1 end
        if left==0 then break end
      end
      if left>0 then ok=false end
    end
    log("SURVEY "..label.." r="..radius.." complete="..tostring(ok))
    if ok then
      helpers.write_file(label..".json",helpers.table_to_json(data))
      return
    end
  end
  error("Survey limit reached")
end)
