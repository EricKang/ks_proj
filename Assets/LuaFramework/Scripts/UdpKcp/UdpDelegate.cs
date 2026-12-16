using LuaInterface;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using UnityEngine;

public class UdpDelegate : MonoBehaviour
{

    Socket client;
    bool StopRecv = false;
    private object lock_o = new object();

    Queue<string> pkg_cache = new Queue<string>();

    private static LuaFunction onopen, onclose, onmesage, onerror;

    private static string server_ip;
    private static int server_port;

    private static UdpDelegate _delegate = null;
    public static UdpDelegate Instance()
    {
        if (_delegate == null)
        {
            GameObject go = new GameObject();
            go.name = "UdpDelegate";
            _delegate = go.AddComponent<UdpDelegate>();
            //_delegate.InitSocket("127.0.0.1",1314);

        }
        return _delegate;
    }

    public static bool IsInited()
    {
        return server_ip != null;//不为空，就不需要初始化
    }

    private void Awake()
    {
        DontDestroyOnLoad(gameObject);


        ///线程问题
        Thread thread = new Thread(ReciveMsg);
        thread.IsBackground = true;
        thread.Start();

    }
    // Start is called before the first frame update
    void Start()
    {

    }

    public static void InitLuaCallback(LuaFunction _onopen, LuaFunction _onclose, LuaFunction _onmesage, LuaFunction _onerror)
    {
        onopen = _onopen;
        onclose = _onclose;
        onmesage = _onmesage;
        onerror = _onerror;
        /*
        onopen.AddRef();
        onclose.AddRef();
        onmesage.AddRef();
        onerror.AddRef();*/
    }

    public void InitSocket(string str_ip, int port)
    {
        server_ip = str_ip;
        server_port = port;
        lock (lock_o)
        {

            client = new Socket(AddressFamily.InterNetwork, SocketType.Dgram, ProtocolType.Udp);

            //client.NoDelay = true;
            /*
            IPAddress iP = IPAddress.Parse(server_ip);
            ///端口号
            IPEndPoint endPoint = new IPEndPoint(iP, server_port);
            ///建立与服务器的远程连接
            client.Connect(endPoint); 
            //SendMsg("");
            */
        }

    }

    public void SendMsg(string msg)
    {

        Thread thread = new Thread(DoSendMsg);
        thread.IsBackground = true;
        thread.Start(msg);/**/
        //DoSendMsg();


    }

    void DoSendMsg(object obj)
    {
        ///获取IP与端口号
        if (server_ip != null)
        {
            EndPoint point = new IPEndPoint(IPAddress.Parse(server_ip), server_port);
            if (client == null)
            {
                Debug.Log("UDP is null");
            }
            string msg = (string)obj;
            client.SendTo(Encoding.UTF8.GetBytes(msg), point);
        }

        /*
        for (int i = 0; i < 100; i++) {
            //Debug.Log("send to udp");
            ///发送内容
            string msg = "Hello:"+i;
            ///将数据发送到指定的ip的主机的端口
            if (client == null) {
                Debug.Log("UDP is null");
            }
            //lock (lock_o) {
                client.SendTo(Encoding.UTF8.GetBytes(msg), point);
            //}
                
        }*/
    }

    /// <summary>
    /// 接收发送给本机ip对应端口号的数据
    /// </summary>
    void ReciveMsg()
    {
        //Socket client = o as Socket;
        //client.Connected
        while (true)
        {
            if (StopRecv)
                return;


            if (client == null)
            {
                continue;
            }
            if (!client.Connected)
            {
                continue;
            }
            try
            {
                ///用来保存发送方的ip和端口号
                EndPoint point = new IPEndPoint(IPAddress.Any, 0);
                ///定义客户端接收到的信息大小
                byte[] buffer = new byte[1024 * 1024];
                ///接收到的信息大小(所占字节数)
                int length = client.Receive(buffer);
                if (length > 0)
                {

                    string message = Encoding.UTF8.GetString(buffer, 0, length);
                    lock (lock_o)
                    {
                        pkg_cache.Enqueue(message);
                    }

                    //Debug.Log("message:" + message);
                }
                //listBox1.Items.Add(point.ToString() + "：" + message);
            }
            catch (Exception e)
            {
                Debug.Log("Exception:" + e.Message);
                Debug.Log("trace:" + e.StackTrace);
                Socket _client = client;
                client = null;
                _client.Close();
            }

        }
    }

    // Update is called once per frame
    void Update()
    {
        lock (lock_o)
        {
            if (pkg_cache.Count > 0)
            {

                string data = pkg_cache.Dequeue();
                //Debug.Log("message:" + data);
                try
                {
                    onmesage.Call(data);
                }
                catch (Exception e)
                {
                    Debug.Log("Udp Err:" + e.Message);
                }
            }

            //pkg_cache.Enqueue(message);

        }
        if (client == null && server_ip != null)
        {
            this.InitSocket(server_ip, server_port);
        }
    }


    private void OnDestroy()
    {
        //关闭通讯线程
        StopRecv = true;
    }
}
