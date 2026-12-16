using ICSharpCode.SharpZipLib.Zip;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using UnityEngine;
using UnityEngine.Events;

public static class FileExtension 
{

    public static void DecompressToDirectory(this Stream source, string targetPath , ZipHelper zh)
    {
        targetPath = Path.GetFullPath(targetPath);
        int total_files = 0;
        int current_files = 0;
        /*
        using (ZipInputStream decompressor = new ZipInputStream(source))
        {
            ZipEntry entry;

            while ((entry = decompressor.GetNextEntry()) != null)
            {
                total_files = total_files + 1;
            }
            //decompressor.Close();

        }*/
        UnzipThreadManager _uzipmanager = UnzipThreadManager.GetInstance();
        using (ZipInputStream decompressor = new ZipInputStream(source)) {

            ZipEntry entry;
            while ((entry = decompressor.GetNextEntry()) != null)
            {
                current_files = current_files + 1;


                string name = entry.Name;
                if (entry.IsDirectory && entry.Name.StartsWith("\\"))
                    name = entry.Name.ReplaceFirst("\\", "");

                /*
                if (entry.IsDirectory && entry.Name.StartsWith("/"))
                    name = entry.Name.ReplaceFirst("/", "");
                */

                string filePath = Path.Combine(targetPath, name);
                filePath = filePath.Replace("\\","/");//符号转移
                string directoryPath = Path.GetDirectoryName(filePath);

                //UnityEngine.Debug.Log("filePath:"+ filePath);

                if (!string.IsNullOrEmpty(directoryPath) && !Directory.Exists(directoryPath))
                    Directory.CreateDirectory(directoryPath);

                if (entry.IsDirectory)
                    continue;
                //List<byte> listbyte = new List<byte>();

                byte[] data = new byte[2048];
                
                //UnityEngine.Debug.Log(" entry.Size:" + entry.Size);
                /*
                while (true) {
                    if (_uzipmanager.IsWiteEnable())
                    {


                        List<byte[]> _list = new List<byte[]>();
                        decompressor.Read(data, 0, data.Length);

                        int bytesRead;
                        while ((bytesRead = decompressor.Read(data, 0, data.Length)) > 0)
                        {

                            //byte[] data_copy = new byte[2048];

                            _list.Add((byte[])(data.Clone()));
                            //streamWriter.Write(data, 0, bytesRead);
                            if (zh != null)
                            {
                                zh.current_file_size = zh.current_file_size + bytesRead;
                            }
                        }

                        _uzipmanager.AddWriteData(filePath, _list);



                        break;
                    }
                    else {
                        Thread.Sleep(50);
                    }
                }*/

                /**/
                //IsWiteEnable
                
                using (FileStream streamWriter = File.Create(filePath))
                {
                    int bytesRead;
                    while ((bytesRead = decompressor.Read(data, 0, data.Length)) > 0)
                    {

                        if (zh != null)
                        {
                            zh.current_file_size = zh.current_file_size + bytesRead;
                        }
                        streamWriter.Write(data, 0, bytesRead);
                    }
                }



            }
            decompressor.Close();
        }
    }

    public static string ReplaceFirst(this string value, string oldValue, string newValue)
    {
        if (string.IsNullOrEmpty(oldValue))
            return value;

        int idx = value.IndexOf(oldValue);
        if (idx == -1)
            return value;
        value = value.Remove(idx, oldValue.Length);
        return value.Insert(idx, newValue);
    }
}
