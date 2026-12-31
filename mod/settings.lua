local function integer(key, value, min, max, order)
  return {type="int-setting", name="geo-"..key, setting_type="runtime-global",
    default_value=value, minimum_value=min, maximum_value=max, order=order}
end

data:extend{
  {type="string-setting", name="geo-difficulty", setting_type="runtime-global",
   default_value="medium", allowed_values={"easy","medium","hard"}, order="a"},
  integer("reference",0,0,1000000,"b"),
  integer("target",2400,1,1000000,"c"),
  integer("margin",20,0,99,"d"),
  integer("bonus",0,0,100,"e"),
  integer("range",32,1,256,"f"),
  {type="string-setting", name="geo-resources", setting_type="runtime-global",
   default_value="uranium-ore,iron-ore", allow_blank=true, order="g"}
}
