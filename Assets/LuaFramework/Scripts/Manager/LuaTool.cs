
using LuaInterface;
using System.Collections;
using System.Collections.Generic;

namespace LuaFramework
{
    public static class LuaTool
    {
        static public LuaTable CreateLuaTable()
        {
            return LuaManager._lua.GetTable("return {}");//(LuaTable)LuaManager._lua.DoString("return {}")[0];
        }

        static public LuaTable CreateLuaTable(IEnumerable objs)
        {
            var table = CreateLuaTable();
            int index = 0;
            foreach (var obj in objs)
            {
                table[index.ToString()] = obj;
                index++;
            }
            return table;
        }

        static public LuaTable CreateLuaTable(IList objs)
        {
            var table = CreateLuaTable();
            int index = 0;
            foreach (var obj in objs)
            {
                table[index.ToString()] = obj;
                index++;
            }
            return table;
        }

        static public LuaTable CreateLuaTable(IDictionary objs)
        {
            var table = CreateLuaTable();

            foreach (string key in objs.Keys)
            {
                table[key] = objs[key];
            }
            return table;
        }

        public static LuaTable toLuaTable(this IEnumerable objs)
        {
            return CreateLuaTable(objs);
        }

        public static LuaTable toLuaTable(this IList objs)
        {
            return CreateLuaTable(objs);
        }

        public static LuaTable toLuaTable(this IDictionary objs)
        {
            return CreateLuaTable(objs);
        }


        /*public static LuaTable toLuaTable(this System.Type T)
        {
            return toLuaTable<T>(null);
        }*/



        public static LuaTable toLuaTable<T>(this T[] objs) {
            var table = CreateLuaTable();

            /*foreach (string key in objs.Keys)
            {
                table[key] = objs[key];
            }*/

            for (int i = 0; i < objs.Length; i++) {
                table[i + 1] = objs[i];
            }

            
            return table;
        }

    }
}