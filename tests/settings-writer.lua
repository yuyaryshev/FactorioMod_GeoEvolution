-- Append to a disposable copy of control.lua ONLY for the runtime settings test.
remote.add_interface("geo-test-writer",{
  set=function(key,value) settings.global["geo-"..key]={value=value} end
})
