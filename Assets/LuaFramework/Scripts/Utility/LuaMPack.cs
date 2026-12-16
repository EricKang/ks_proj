using CS;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;


namespace LuaFramework
{

    public class LuaMPack : MPackMap
    {

        public static LuaMPack CreateLuaMPack() {
            return new LuaMPack();
        }

        public static MPackArray CreatePackArray() {
            return new MPackArray();
        }

        public void AddInt(string key , int val) {
            this[key] = MPack.From(val);
        }

        public void AddString(string key, string val)
        {
            this[key] = MPack.From(val);
        }
        public void AddSbyte(string key, sbyte val)
        {
            this[key] = MPack.From(val);
        }

        public void AdduShort(string key, ushort val)
        {
            this[key] = MPack.From(val);
        }

        public void AddShort(string key, short val)
        {
            this[key] = MPack.From(val);
        }

        public void AddLong(string key, long val)
        {
            this[key] = MPack.From(val);
        }
        public void AddUint(string key, uint val)
        {
            this[key] = MPack.From(val);
        }
        public void AddByte(string key, byte val)
        {
            this[key] = MPack.From(val);
        }
        public void AddUlong(string key, ulong val)
        {
            this[key] = MPack.From(val);
        }
        public void AddBool(string key, bool val)
        {
            this[key] = MPack.From(val);
        }

        public void AddMPack(string key, MPack val) {
            this[key] = MPack.From(val);
        }


        public void AddMPackArray(string key , MPackArray val) {
            this[key] = val;
        }
        
        public byte[] GetEncodeToBytes()
        {
            return this.EncodeToBytes();
        }
    }
}
