local path=arg[1] or "/www/docroot/modals/diagnostics-speedtest-modal.lp"
local f=assert(io.open(path)); local s=f:read("*a"); f:close()
local original=s
local function replace(old,new)
 if s:find(new,1,true) then return end
 local a,b=s:find(old,1,true)
 assert(a,"Unsupported GUI: "..old)
 assert(not s:find(old,b+1,true),"Ambiguous GUI")
 s=s:sub(1,a-1)..new..s:sub(b+1)
end
if not s:find("CLOUDFLARE_URL_FIX",1,true) then
 local old=assert(s:match('  data%.url = "<a[^\n]+'))
 replace(old,"  -- CLOUDFLARE_URL_FIX\n  if id and url ~= \"\" then\n  "..old.."\n  else\n    data.url = \"Cloudflare (local result)\"\n  end")
end
local logo=[[  <svg id="cloudflare-speedtest-logo" xmlns="http://www.w3.org/2000/svg" width="240" height="42" viewBox="0 0 240 42"><g transform="translate(0,2) scale(0.8)"><path fill="#F48120" d="M8 32a9 9 0 0 1 0-18 12 12 0 0 1 8-2 17 17 0 0 1 32 5l-5 15Z"/><path fill="#FAAD3F" d="M46 19a10 10 0 0 1 13 13H45Z"/></g><text x="54" y="19" fill="var(--RGB_TXT)" font-family="Arial,sans-serif" font-size="19" font-weight="bold">CLOUDFLARE</text><text x="54" y="38" textLength="132" lengthAdjust="spacing" fill="#F48120" font-family="Arial,sans-serif" font-size="19" font-weight="bold" letter-spacing="0">SPEED TEST</text></svg>\]]
replace('  <svg height="24" width="200"><use xlink:href="#logo_speedtest"></use></svg>\\',logo)
replace('v=(v+(max/200)).toFixed(2);','v=(v+(Math.max(max/200,0.01))).toFixed(2);')
replace('tch.loadModal($(".modal form").attr("action")+"?start=true");','tch.loadModal("modals/diagnostics-speedtest-modal.lp?start=true");')
assert(loadstring(s))
if s==original then return end
f=assert(io.open(path..".tmp","w")); f:write(s); f:close(); assert(os.rename(path..".tmp",path))
