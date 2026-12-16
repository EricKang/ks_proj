local BattleRand = {
	
   debug_nums = {}
}

BattleRand.seed = 5;

BattleRand.seededRandom = function(max, min , print_delegate) 
   max = max or 1
   min = min or 0

   --[[if print_delegate ~= nil then
      print_delegate("before seed:"..BattleRand.seed)
   end]]
   BattleRand.seed = (BattleRand.seed * 9301 + 49297) % 233280
   if print_delegate ~= nil then
      print_delegate("seededRandom:"..max.."  min:"..min.."  seed:"..BattleRand.seed)
   end
   local rnd = BattleRand.seed / 233280.0

   return min + rnd * (max - min)
 end

 
BattleRand.randInt = function(max, min,print_delegate) 
   min = min + 1;

   local num = BattleRand.seededRandom(max, min , print_delegate);
   --print("num:"..num);
   --server_print("BattleRand.randInt  !!!!!!!!!!!!!!!!!!!!!!!!!! "..max.."    "..min);
   table.insert( BattleRand.debug_nums,max.."_"..min..":"..num ) 

   
   --[[if print_delegate ~= nil then
      print_delegate("max:"..max);
      print_delegate("min:"..min);
      print_delegate("num:"..num);
   end]]


   local fnum = math.floor(num);
   if fnum > min then
      return min;
   else
      return fnum;
   end
   --[[
   if num - fnum > 0.5 then
   		return fnum;
   else
   		return math.ceil(num);

   end]]
   
end



return BattleRand;