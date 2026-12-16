using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using UnityEngine;

public class UnzipThreadManager 
{
    public class UnzipPms
    {
        public string file_path;
        public List<byte[]> data_list;

    }

    private static UnzipThreadManager _manager;

    public static UnzipThreadManager GetInstance() {
        lock (update_o)
        {
            if (_manager == null) {
                _manager = new UnzipThreadManager();
            }
        }
        return _manager;
    }

    private Queue<UnzipPms> byte_list = new Queue<UnzipPms>();
    private static object update_o = new object();
    private int list_count = 0;

    private int thread_count = 0;

    public void AddWriteData(string  path , List<byte[]> data_list) {

        lock (update_o) {
            UnzipPms up = new UnzipPms();
            up.file_path = path;
            up.data_list = data_list;
            byte_list.Enqueue(up);
            list_count = byte_list.Count;
        }

        int current_thread = 0;

        lock (update_o)
        {
            current_thread = thread_count;
        }

        if (current_thread < 10) {
            Thread recvThread = new Thread(this.StartThread);
            recvThread.Start();
        }
    }

    private void StartThread() {
        lock (update_o)
        {
            thread_count = thread_count + 1;

        }


        UnzipPms up = null;
        while (true) {
            lock (update_o)
            {
                if (byte_list.Count > 0)
                {
                    up = byte_list.Dequeue();
                }
                else {
                    up = null;
                }
                list_count = byte_list.Count;

            }


            //开始写入
            if (up != null)
            {
                using (FileStream streamWriter = File.Create(up.file_path))
                {
                    //streamWriter.Write(up.data, 0, up.data.Length);
                    for (int i = 0; i < up.data_list.Count; i++) {
                        streamWriter.Write(up.data_list[i], 0, up.data_list[i].Length );
                    }
                }

            }
            else {
                break;
            }

        }
        


        lock (update_o)
        {
            thread_count = thread_count - 1;
        }
    }

    public bool IsUnzipThreadEnd() {
        int current = 0;
        lock (update_o)
        {
            current = thread_count;
        }
        if (current == 0) {
            return true;
        }
        return false;
    }


    //是否可以添加到队列
    public bool IsWiteEnable() {
        return list_count < 10;
    }




}
