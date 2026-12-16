-- local print = print
-- local tconcat = table.concat
-- local tinsert = table.insert
-- local srep = string.rep
-- local type = type
-- local pairs = pairs
-- local tostring = tostring
-- local next = next

-- local function print_r(root)
-- 	local cache = {  [root] = "." }
-- 	local function _dump(t,space,name)
-- 		local temp = {}
-- 		for k,v in pairs(t) do
-- 			local key = tostring(k)
-- 			if cache[v] then
-- 				tinsert(temp,"+" .. key .. " {" .. cache[v].."}")
-- 			elseif type(v) == "table" then
-- 				local new_key = name .. "." .. key
-- 				cache[v] = new_key
-- 				tinsert(temp,"+" .. key .. _dump(v,space .. (next(t,k) and "|" or " " ).. srep(" ",#key),new_key))
-- 			else
-- 				tinsert(temp,"+" .. key .. " [" .. tostring(v).."]")
-- 			end
-- 		end
-- 		return tconcat(temp,"\n"..space)
-- 	end
-- 	print(_dump(root, "",""))
-- end

local function print_r ( t )  
    local print_r_cache={}
    local function sub_print_r(t,indent)
        if (print_r_cache[tostring(t)]) then
            print(indent.."*"..tostring(t))
        else
            print_r_cache[tostring(t)]=true
            if (type(t)=="table") then
                for pos,val in pairs(t) do
                    if (type(val)=="table") then
                        print(indent.."["..pos.."] => "..tostring(t).." {")
                        sub_print_r(val,indent..string.rep(" ",string.len(pos)+8))
                        print(indent..string.rep(" ",string.len(pos)+6).."}")
                    elseif (type(val)=="string") then
                        print(indent.."["..pos..'] => "'..val..'"')
                    else
                        print(indent.."["..pos.."] => "..tostring(val))
                    end
                end
            else
                print(indent..tostring(t))
            end
        end
    end
    if (type(t)=="table") then
        print(tostring(t).." {")
        sub_print_r(t,"  ")
        print("}")
    else
        sub_print_r(t,"  ")
    end
    print()
end

return print_r