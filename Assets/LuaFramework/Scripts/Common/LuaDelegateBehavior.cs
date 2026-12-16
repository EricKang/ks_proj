using LuaInterface;
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;


namespace LuaFramework
{

    public class LuaDelegateBehavior : MonoBehaviour {

        LuaFunction _onstart ,   _onupdate ,   _ondestroy , _onfixupdate , _onlastupdate , _onpause, _onresume, _onquit;

        private Dictionary<string, LuaFunction> buttons = new Dictionary<string, LuaFunction>();
        private Dictionary<string, LuaFunction> keywordevents = new Dictionary<string, LuaFunction>();



        void OnApplicationPause(bool pauseStatus)
        {
            if (!pauseStatus)
            {
                //TapDB.onResume();
                if (this._onresume != null) {
                    this._onresume.Call();
                }
            }
            else
            {
                if (_onpause != null) {
                    _onpause.Call();
                }
                //TapDB.onStop();
            }
            //Debug.Log("OnApplicationPause");
        }

        void OnApplicationQuit()
        {

            if (_onquit != null)
            {
                _onquit.Call();
            }
        }

        // Use this for initialization
        void Start () {

            if (this._onstart != null)
            {
                try
                {
                    this._onstart.Call(this.gameObject);
                }
                catch (Exception e) {
                }
                
            }
	    }

        
	
	    // Update is called once per frame
	    void Update () {
            //Debug.Log("LuaFrame on Update");
            if (this._onupdate != null) {
                try
                {
                    this._onupdate.Call(this.gameObject);
                }
                catch (Exception e) {
                    Debug.Log("e.Message:" + e.Message);
                }
                
            }
	    }


        private void FixedUpdate()
        {
            if (this._onfixupdate != null)
            {
                try
                {
                    this._onfixupdate.Call(this.gameObject);
                }
                catch (Exception e) {
                }
                
            }
        }

        private void LateUpdate()
        { 
            if (this._onlastupdate != null) {
                try
                {
                    this._onlastupdate.Call(this.gameObject);
                }
                catch (Exception e) {
                }
            } 
        }


        public void InitDelegate(LuaFunction _onstart , LuaFunction _onupdate , LuaFunction _ondestroy   )
		{
			if (_onstart != null)
			{
				//_onstart.AddRef();

			}
			if (_onupdate != null)
			{
				//_onupdate.AddRef();

			}
			if (_ondestroy != null)
			{
				//_ondestroy.AddRef();

			} 
			this._onstart = _onstart;
            this._onupdate = _onupdate;
            this._ondestroy = _ondestroy;
        }

        public void SetOnStartDelegate(LuaFunction _onstart)
        {
            if (_onstart != null)
            {
                //_onstart.AddRef();

            }
            this._onstart = _onstart;
        }

        public void SetOnResumeDelegate(LuaFunction _onresume)
        {
            if (_onresume != null)
            {
                //_onstart.AddRef();

            }
            this._onresume = _onresume;
        }

        public void SetOnPauseDelegate(LuaFunction _onpause)
        {
            if (_onpause != null)
            {
                //_onstart.AddRef();

            }
            this._onpause = _onpause;
        }
        public void SetOnQuiteDelegate(LuaFunction _onquit)
        {
            if (_onquit != null)
            {
                //_onstart.AddRef();

            }
            this._onquit = _onquit;
        }

        public void SetOnUpdateDelegate(LuaFunction _onupdate)
		{
			if (_onupdate != null)
			{
				//_onupdate.AddRef();

			}
			this._onupdate = _onupdate;
        }

        public void SetOnDestroyDelegate(LuaFunction _ondestroy)
		{
			if (_ondestroy != null)
			{
				//_ondestroy.AddRef();

			}
			this._ondestroy = _ondestroy;
        }

        public void SetOnFixUpdateDelegate(LuaFunction _onfixupdate)
		{
			if (_onfixupdate != null)
			{
				//_onfixupdate.AddRef();

			}
			this._onfixupdate = _onfixupdate;
        }

        public void SetOnLastUpdateDelegate(LuaFunction _onlastupdate)
		{
			if (_onlastupdate != null)
			{
				//_onlastupdate.AddRef();

			}
			this._onlastupdate = _onlastupdate;
        }


        /// <summary>
        /// 清除代理事件
        /// </summary>
        public void ClearDelegates()
        {
            if (this._onstart != null)
            {
                this._onstart.Dispose();
            }
            if (this._onupdate != null)
            {
                this._onupdate.Dispose();
            }
            if (this._ondestroy != null)
            {
                this._ondestroy.Dispose();
            }
            if (this._onfixupdate != null)
            {
                this._onfixupdate.Dispose();
            }
            if (this._onlastupdate != null)
            {
                this._onlastupdate.Dispose();
            }
        }


        protected void OnDestroy()
        { 

            if (this._ondestroy != null)
            {
                try
                {
                    this._ondestroy.Call(this.gameObject);
                }
                catch (Exception e) {
                    Debug.LogError("LuaDelegateBehavior:"+e.ToString());
                }
            }

            
            this.ClearDelegates();
            ClearClick();//清理点击事件
            
        }

        /// <summary>
        /// 添加单击事件
        /// </summary>
        public void AddClick(GameObject go, LuaFunction luafunc)
        {
            if (go == null || luafunc == null) return;
            buttons.Add(go.name, luafunc);




            var btn = go.GetComponent<Button>();
            btn.onClick.AddListener(
                () => {
                    try
                    {
                        luafunc.Call(go);
                    }
                    catch (Exception e) {
                    }
                    
                }
            );
        }

        /// <summary>
        /// 删除单击事件
        /// </summary>
        /// <param name="go"></param>
        public void RemoveClick(GameObject go)
        {
            if (go == null) return;
            LuaFunction luafunc = null;
            if (buttons.TryGetValue(go.name, out luafunc))
            {
                luafunc.Dispose();
                luafunc = null;
                buttons.Remove(go.name);
            }
        }


        /// <summary>
        /// 清除单击事件
        /// </summary>
        public void ClearClick()
        {
            foreach (var de in buttons)
            {
                if (de.Value != null)
                {
                    de.Value.Dispose();
                }
            }
            buttons.Clear();
        }

        public void ClearKeywordFunc() {
            foreach (var de in keywordevents)
            {
                if (de.Value != null)
                {
                    de.Value.Dispose();
                }
            }
            keywordevents.Clear();
        }

        public void AddFrameEvent( string eventname , LuaFunction _onevent) {
            keywordevents[eventname] = _onevent;
        }

        public void OnAnimEvent(string eventname) {
            if (keywordevents != null && keywordevents[eventname] != null) {

                keywordevents[eventname].Call(eventname,this.gameObject);

            }
        }

    }
}
