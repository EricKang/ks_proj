using C5;
using CS;
using LG;
using LuaInterface;

using System; 
using System.Collections.Generic;

using System.IO;
using System.Net;
using System.Threading;
using UnityEngine;
using TcpClient = System.Net.Sockets.TcpClient;

namespace LuaFramework
{

    public class TcpSocketDelegate : MonoBehaviour
    {

        TcpClient client;
        private Thread recvThread;
        private int dis_frame = 0;
        private object o = new object();

        //private System.Collections.Generic.IList<string> pkg_cache = null;

        Queue<string> pkg_cache = new Queue<string>();
        Queue<string> send_cache = new Queue<string>();

        bool StopRecv = false;
        int _frame = 0;

        bool isConnected = false;

        LuaFunction onopen, onclose, onmesage, onerror;

        public static TcpSocketDelegate InstanceDelegate(LuaFunction _onopen , LuaFunction _onclose, LuaFunction _onmesage, LuaFunction _onerror )
        {
            /*
            _onopen.AddRef();
            _onclose.AddRef();
            _onmesage.AddRef();
            _onerror.AddRef(); 
            */
            GameObject _go = new GameObject();
            _go.name = "TcpSocketDelegate";

            TcpSocketDelegate _td = _go.AddComponent<TcpSocketDelegate>();


            _td.onopen = _onopen;
            _td.onclose = _onclose;
            _td.onmesage = _onmesage;
            _td.onerror = _onerror;

            return _td;
        }

        public void EmptyDelegate() {
            lock (client) {
                this.onopen = null;
                this.onclose = null;
                this.onmesage = null;
                this.onerror = null;
            }
            
        }

        private void Awake()
        {
            //pkg_cache = new ArrayList<string>();
            DontDestroyOnLoad(this.gameObject);
            /*client = new TcpClient();
            client.NoDelay = true;

            client.SendTimeout = 3000;
            client.ReceiveTimeout = 3000;  //3秒发送接收超时

            client.SendBufferSize = 1024;
            client.ReceiveBufferSize = 1024 * 128;
            */

            recvThread = new Thread(Receive);
            recvThread.IsBackground = true;
            recvThread.Start();

            
        }

        // Start is called before the first frame update
        void Start()
        {




            //client.Connect("127.0.0.1", 6666); Dequeue

            //Debug.Log("client.Connected11:" + client.Connected);
            /*client.BeginConnect(IPAddress.Parse("127.0.0.1"), 6666,(IAsyncResult ar) => {
                Debug.Log("Connect Success");

                SendMsg("client data中文nt data中文nt d");

            },null);*/


        }

        public void BeginConnect(string _ip, int port)
        {

            client = new TcpClient();


            client.NoDelay = true;

            client.SendTimeout = 3000;
            client.ReceiveTimeout = 3000;  //3秒发送接收超时

            client.SendBufferSize = 1024;
            client.ReceiveBufferSize = 1024 * 256;
            //StopRecv = false;



            //Debug.Log("BeginConnect:" + _ip); client != null && client.Client != null && client.Connected
            client.BeginConnect((_ip), port, (IAsyncResult ar) =>
            {
                //Debug.Log("BeginConnect: succ" + _ip);
            }, null);

        }

        public void BeginConnectIPAddress(string _ip, int port)
        {

            client = new TcpClient();


            client.NoDelay = true;

            client.SendTimeout = 3000;
            client.ReceiveTimeout = 3000;  //3秒发送接收超时

            client.SendBufferSize = 1024;
            client.ReceiveBufferSize = 1024 * 256;
            //StopRecv = false;



            //Debug.Log("BeginConnect:" + _ip); client != null && client.Client != null && client.Connected
            client.BeginConnect( IPAddress.Parse(_ip), port, (IAsyncResult ar) =>
            {
                //Debug.Log("BeginConnect: succ" + _ip);
            }, null);

        }

        public void BeginConnectDomain(string _ip, int port)
        {

            client = new TcpClient();


            client.NoDelay = true;

            client.SendTimeout = 3000;
            client.ReceiveTimeout = 3000;  //3秒发送接收超时

            client.SendBufferSize = 1024;
            client.ReceiveBufferSize = 1024 * 256;
            //StopRecv = false;



            //Debug.Log("BeginConnect:" + _ip); client != null && client.Client != null && client.Connected
            client.BeginConnect(_ip , port, (IAsyncResult ar) =>
            {
                //Debug.Log("BeginConnect: succ" + _ip);
            }, null);

        }




        public void SendMsg(string data) {

            send_cache.Enqueue(data);

            /*
            byte[] byts = System.Text.Encoding.UTF8.GetBytes(data);// Convert.FromBase64String(data);
        
            byte[] lenBytes = ((ushort)byts.Length).ToBytes();
        

            using (var ms = new MemoryStream()) {
                //头
                ms.Write(lenBytes,0, lenBytes.Length);
                //内容
                ms.Write(byts, 0, byts.Length);

                var msdata = ms.ToArray();
                lock (client)
                {
                    var s = client.GetStream();
                    s.Write(msdata, 0, msdata.Length);
                }
            
            }

            */

        }

        // Update is called once per frame
        void Update()
        {

            //Debug.Log("client.Available:" + client.Available);

            /*_frame = _frame + 1;
            if (client.Connected) {
                //SendMsg("frame:"+_frame * 10000 + "");
            }*/
            if (client == null) {
                return;
            }
            //lock (client) {
            if (Monitor.TryEnter(client)) {

                //Debug.Log("client.Connected:"+ client.Connected);
                if (!client.Connected)
                {
                    dis_frame = dis_frame + 1;

                    if (dis_frame >= 300) {
                        dis_frame = 0;
                        if (this.onclose != null) {
                            this.onclose.Call();
                        }
                        
                    }

                }
                else {
                    dis_frame = 0;
                }

                if (isConnected != client.Connected) {
                    isConnected = client.Connected;
                    if (isConnected)
                    {
                        //Debug.Log("isConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnectedisConnected");

                        try
                        {
                            //onmesage
                            //this.onmesage.Call(str);
                            if (this.onopen != null) {
                                this.onopen.Call(client);
                            }
                            
                        }
                        catch (Exception e)
                        {
                            //Debug.Log("isConnected:"+e.Message);
                        }
                    }
                    else {
                        try
                        {
                            //onmesage
                            //this.onmesage.Call(str);

                            if (this.onclose != null)
                            {
                                this.onclose.Call(client);
                            }
                        }
                        catch (Exception e)
                        {

                        }
                    }

                }


                if (client.Connected && send_cache.Count > 0) {


                    string data = send_cache.Dequeue();

                    byte[] byts = System.Text.Encoding.UTF8.GetBytes(data);// Convert.FromBase64String(data);

                    byte[] lenBytes = ((ushort)byts.Length).ToBytes();


                    using (var ms = new MemoryStream())
                    {
                        //头
                        ms.Write(lenBytes, 0, lenBytes.Length);
                        //内容
                        ms.Write(byts, 0, byts.Length);

                        var msdata = ms.ToArray();
                        //lock (client)
                        {

                            try
                            {
                                var s = client.GetStream();
                                s.Write(msdata, 0, msdata.Length);
                            }
                            catch (Exception e) {
                                //this.onclose.Call();
                            }
                            
                        }

                    }


                }

                Monitor.Exit(client);

            }


            //lock (o) {
            if (Monitor.TryEnter(o)) { 

                if (pkg_cache.Count > 0) {

                    string str = pkg_cache.Dequeue();
                    if (this.onmesage != null) {
                        try
                        {
                            //onmesage
                            this.onmesage.Call(str);
                        }
                        catch (Exception e) {
                            Debug.Log("E:"+e.Message);
                        }
                    }
                    //Debug.Log("PKG_CACHE:"+ str);
                }
                Monitor.Exit(o);
            }


        }

        public void StopTcp() {
            StopRecv = true;
        }

        private void Receive()
        {
        
            while (true)
            {

                Thread.Sleep(50);
                if (StopRecv)
                    return;


                try
                {
                    if (client == null || client.Client == null) {
                        continue;
                    }

                    if (client.Available < 3)
                    {
                        Thread.Sleep(50);
                        continue;
                    }
                }
                catch (Exception e)
                {
                    Thread.Sleep(50);
                    continue;
                }


                try
                {

                    lock (client) {


                        var s = client.GetStream();

               
                        byte[] len = s.Read(2);

                        short _len = len.ToShort();

                         
                        while (_len > client.Available)
                        {
                            //Debug.Log(" _len > client.Available ");
                            if (StopRecv)
                            {
                                client.Close();
                                return;
                            }
                            Thread.Sleep(50);
                        }
                        //Debug.Log("_len > client.Available"); 

                        

                        byte[] byte_data = s.Read(_len);

                        //Debug.Log("client.Available:"+ client.Available);


                        string bdata = System.Text.Encoding.UTF8.GetString(byte_data);
                        lock (o) {

                            //pkg_cache.Add(bdata);
                            pkg_cache.Enqueue(bdata);

                        }
                    }

                }
                catch (Exception e)
                {


                    Debug.Log("e:" + e.Message );


                }
            }
        
    
        }

        private void OnDestroy()
        {
            //关闭通讯线程
            StopRecv = true;
        }
    }


}
