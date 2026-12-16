using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using CS;


namespace LuaFramework
{

    public class MPackHelper
    {

        /*
        "byte":   "byte",
	"int":    "int",
	"int8":   "sbyte",
	"int16":  "short",
	"int32":  "int",
	"int64":  "long",
	"uint":   "uint",
	"uint8":  "byte",
	"uint16": "ushort",
	"uint32": "uint",
	"uint64": "ulong",
	"string": "string",
	"bool":   "bool", 
        */

        public static string MPackKeyToString(MPack mp, string key)
        {
            return mp[key].To<string>();
        }

        public static int MPackKeyToInt(MPack mp, string key)
        {
            return mp[key].To<int>();
        }

        public static sbyte MPackKeyToSByte(MPack mp, string key)
        {

            return mp[key].To<sbyte>();
        }
        public static short MPackKeyToShort(MPack mp, string key)
        {

            return mp[key].To<short>();
        }

        public static long MPackKeyToLong(MPack mp, string key)
        {
            return mp[key].To<long>();
        }

        public static uint MPackKeyToUint(MPack mp, string key)
        {
            return mp[key].To<uint>();
        }

        public static byte MPackKeyToByte(MPack mp, string key)
        {
            return mp[key].To<byte>();
        }

        public static ushort MPackKeyToUshort(MPack mp, string key)
        {
            return mp[key].To<ushort>();
        }

        public static ulong MPackKeyToUlong(MPack mp, string key)
        {
            return mp[key].To<ulong>();
        }


        public static bool MPackKeyToBool(MPack mp, string key)
        {
            return mp[key].To<bool>();
        }

        public static MPack MPackWithKey(MPack mp , string _key ) {
            return mp[_key];
        }



    }
}
