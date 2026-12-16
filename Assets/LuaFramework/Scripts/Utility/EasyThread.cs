using System;
using System.Collections.Generic;
using System.Threading;

/// <summary>
/// 简单的线程类
/// </summary>
public class EasyThread
{

    public static List<Thread> thread_list = new List<Thread>();

    Thread m_Thread;
    /// <summary>
    /// 线程方法
    /// </summary>
    public Action m_CallBack;
    /// <summary>
    /// 线程id
    /// </summary>
    static int workerId = 0;

    /// <summary>
    /// 构造方法
    /// </summary>
    /// <param name="cb">线程方法</param>
    /// <param name="priority">线程优先级</param>
    public EasyThread(Action cb, ThreadPriority priority = ThreadPriority.Normal)
    {
        m_Thread = new Thread(Run);
        thread_list.Add(m_Thread);
        //m_Thread.IsBackground = true;
        m_CallBack = cb;
        m_Thread.Priority = priority;

        workerId++;
        UnityEngine.Debug.LogFormat("ThreadId is {0}", workerId);

        
    }

    public static void CloseAllThread() {
        for(int i = 0; i < thread_list.Count; i++) {
            if (thread_list[i].IsAlive) {
                thread_list[i].Abort();
            }
        }
    }

    /// <summary>
    /// 是否活着
    /// </summary>
    /// <returns></returns>
    public bool IsAlive()
    {
        return m_Thread.IsAlive;
    }

    /// <summary>
    /// 启动线程
    /// </summary>
    public void Start()
    {
        m_Thread.Start();
    }

    /// <summary>
    /// 执行线程方法
    /// </summary>
    void Run()
    {
        m_CallBack();
    }
}
