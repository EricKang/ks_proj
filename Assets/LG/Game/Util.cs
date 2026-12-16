

using UnityEngine;

namespace LG
{


    public static class Util
    {


        public static string ToHex(this Color c)
        {
            var r = Mathf.RoundToInt(c.r * 255f).ToString("X2");
            var g = Mathf.RoundToInt(c.g * 255f).ToString("X2");
            var b = Mathf.RoundToInt(c.b * 255f).ToString("X2");
            var a = Mathf.RoundToInt(c.a * 255f).ToString("X2");
            return string.Format("{0}{1}{2}{3}", r, g, b, a);
        }
		

        public static byte[] ToBytes(this short v)
        {
            var b = new byte[2];
            b[0] = (byte)(v >> 8);
            b[1] = (byte)(v);
            return b;
        }

        public static short ToShort(this byte[] b)
        {
            if (b.Length != 2) return 0;
            return (short)(b[1] | b[0] << 8);
        }
        public static byte[] ToBytes(this int v)
        {
            var b = new byte[4];
            b[0] = (byte)(v >> 24);
            b[1] = (byte)(v >> 16);
            b[2] = (byte)(v >> 8);
            b[3] = (byte)(v);
            return b;
        }



        public static long ToLong(this byte[] b)
        {
            if (b.Length != 8) return 0;
            return (b[7] | b[6] << 8 | b[5] << 16 | b[4] << 24 |
                    b[3] << 32 | b[2] << 40 | b[1] << 48 | b[0] << 56);
        }

        public static int ToInt(this byte[] b)
        {
            if (b.Length != 4) return 0;
            return (b[3] | b[2] << 8 | b[1] << 16 | b[0] << 24);
        }

        public static byte[] ToBytes(this long v)
        {
            var b = new byte[8];
            b[0] = (byte)(v >> 56);
            b[1] = (byte)(v >> 48);
            b[2] = (byte)(v >> 40);
            b[3] = (byte)(v >> 32);
            b[4] = (byte)(v >> 24);
            b[5] = (byte)(v >> 16);
            b[6] = (byte)(v >> 8);
            b[7] = (byte)(v);
            return b;
        }
        
        
        public static byte[] ToBytes(this uint v)
        {
            var b = new byte[4];
            b[0] = (byte)(v >> 24);
            b[1] = (byte)(v >> 16);
            b[2] = (byte)(v >> 8);
            b[3] = (byte)(v);
            return b;
        }

        public static byte[] ToBytes(this ushort v)
        {
            var b = new byte[2];
            b[0] = (byte)(v >> 8);
            b[1] = (byte)(v);
            return b;
        }
       
		

    }



}
