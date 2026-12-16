using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.Networking;

public class AsynDownloadMono : MonoBehaviour
{
    bool isWriting = false;
    object lock_obj = new object();
    WaitUntil wait;
    WaitUntil wait_pause;
    bool isPause = false;
    bool isStop = false;

    static int debug_log_count = 0;

    public static List<byte[]> arr_cache = new List<byte[]>();//防止被释放而闪退

    public byte[] caching_data = null;
    public string file_savearr = "";
    UnityWebRequest webRequest = null;

    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        debug_log_count++;
        if (debug_log_count >= 60) {
            debug_log_count = 0;
            for (int i = 0; i < arr_cache.Count; i++)
            {
                //Debug.Log("arr_cache[" + i + "].Length:" + arr_cache[i].Length);//防止被释放而闪退
            }
        }
        
    }



    public void DownLoadList(List<string> _list , UnityAction action ) {
        wait = new WaitUntil(() => {

            bool _writing = true;
            lock (lock_obj)
            {
                _writing = isWriting;
            }
            return !_writing;
        } );
        StartCoroutine(DoDownloadList( _list , action) );

        wait_pause = new WaitUntil(() => {
            return !this.isPause;
        });

        }

    //暂停下载
    public void Pause(bool pause)
    {
        isPause = pause;

    }

    public void Stop(bool stop) {
        isStop = stop;
    }

    IEnumerator DoDownloadList(List<string> _list, UnityAction action)
    {

        int i = 0;
        while (true) {
            if (i >= _list.Count ) {
                break;
            }
            string fileurl = _list[i];

            string[] arr = fileurl.Split('|');
            string fileUrlStr = arr[0];
            string localfileStr = arr[1];


            webRequest = UnityWebRequest.Get(fileUrlStr); 
            yield return webRequest.SendWebRequest(); 
            //异常处理，很多博文用了error!=null这是错误的，请看下文其他属性部分
            if (webRequest.isHttpError || webRequest.isNetworkError) {
                Debug.Log("error:"+ fileUrlStr);
            }
            else
            {
                Debug.Log("get file:"+ fileUrlStr);
                isWriting = true; 
                caching_data = webRequest.downloadHandler.data;
                
                file_savearr = localfileStr; 
                Thread recvThreadDownload = new Thread(  (this.AsyncSaveFile));
                recvThreadDownload.IsBackground = true; 
                recvThreadDownload.Start( ); 

                yield return wait;

 
                yield return wait_pause;

                if (isStop)
                {
                    yield break;
                }
 
                action.Invoke(); 
                i++;

            }

        }

    }
    void AsyncSaveFile( ) {
        //Dictionary<string, object> pms = (Dictionary<string, object>)pmsobj;
 
        File.WriteAllBytes((string)file_savearr, (byte[])caching_data);
        
        lock (lock_obj)
        {
            //写入完毕
            isWriting = false;
        }
    }

    
     
}
