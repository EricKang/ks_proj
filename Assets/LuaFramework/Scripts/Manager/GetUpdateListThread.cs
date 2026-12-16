using LuaFramework;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

public class GetUpdateListThread 
{
    public GameManager gm;
    public string thread_dataPath = "";
    public Dictionary<string, string> thread_update_file_dic;
    public object update_list_o = new object();
    public long update_list_size = 0;
    public bool isFinished = false;
    public List<string> thread_update_list = null;
    public void StartRun() {

        List<string> update_list = new List<string>();

        foreach (var up_dic in thread_update_file_dic)
        {
            string localfile = (thread_dataPath + up_dic.Key).Trim();
            string[] temp = up_dic.Value.Split('|');
            string md5 = temp[0].Trim();
            long fsize = 0;
            if (temp.Length > 1)
            {
                fsize = long.Parse(temp[1]);
            }
            if (File.Exists(localfile))
            {
                string localMd5 = Util.md5file(localfile);
                if (!md5.Equals(localMd5.Trim()))
                {
                    this.update_list_size += fsize;
                    update_list.Add(up_dic.Key);
                }
            }
            else
            {
                this.update_list_size += fsize;
                update_list.Add(up_dic.Key);
            }
            /*
            lock (update_list_o)
            {

                check_update_count = check_update_count + 1;//监测下载进度条
            }*/

            //this.gm.AddCheckUpdate();
            


        }
        
        lock (update_list_o)
        {
            //this.update_list = update_list;
            thread_update_list = update_list;
            this.isFinished = true;
        }

    }
}

    


