local path=arg[1] or "/usr/share/transformer/mappings/rpc/gui.speedtest.map"
local f=assert(io.open(path)); local s=f:read("*a"); f:close()
if s:find("CLOUDFLARE_BACKEND",1,true) then return end
local function replace(pattern,value)
 local n
 s,n=s:gsub(pattern,function() return value end)
 assert(n==1,"Unsupported mapping: "..pattern)
end
replace("local status_cmd = [^\n]+",[[local status_cmd = "pgrep -f '[/]root/cloudflare-speedtest/speedtest'"]])
replace("local start_cmd_fmt = [^\n]+",[[local start_cmd_fmt = "/root/cloudflare-speedtest/speedtest > /tmp/cloudflare-speedtest.log 2>&1 &"]])
local code=[[
  -- CLOUDFLARE_BACKEND
  for name in lfs.dir("/root/cloudflare-speedtest") do
    if name:match("^result%-%d+%.json$") then
      local h=io.open("/root/cloudflare-speedtest/"..name)
      if h then
        local r=dkjson.decode(h:read("*a")); h:close()
        if type(r)=="table" and type(r.timestamp)=="number" and type(r.download)=="number" and type(r.upload)=="number" then
          table.insert(results_cache.results,{
            type="result",local_timestamp=tostring(r.timestamp),
            isp=r.isp or "Unknown ISP",
            server={name="Cloudflare",location=r.server=="SYD" and "Sydney" or r.server,host="speed.cloudflare.com"},
            ping={latency=r.latency},download={bandwidth=r.download*125000},
            upload={bandwidth=r.upload*125000},result={url=""}
          })
        end
      end
    end
  end
  table.sort(results_cache.results,function(a,b) return tonumber(a.local_timestamp)>tonumber(b.local_timestamp) end)
  results_cache.keys={}
  for i=1,#results_cache.results do results_cache.keys[i]=tostring(i) end
]]
replace("  return results_cache.results,results_cache.keys\nend",code.."  return results_cache.results,results_cache.keys\nend")
replace('return format%("%%.2f",result.ping.latency%)','return type(result.ping.latency)=="number" and format("%.2f",result.ping.latency) or "N/A"')
replace('return format%("%%.2f",result.download.latency.iqm%)','return result.download.latency and format("%.2f",result.download.latency.iqm) or "N/A"')
replace('return format%("%%.2f",result.upload.latency.iqm%)','return result.upload.latency and format("%.2f",result.upload.latency.iqm) or "N/A"')
replace('return format%("%%.1f",result.packetLoss or 0%)','return result.packetLoss and format("%.1f",result.packetLoss) or "N/A"')
assert(loadstring(s))
f=assert(io.open(path..".tmp","w")); f:write(s); f:close(); assert(os.rename(path..".tmp",path))
