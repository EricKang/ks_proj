using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using UnityEngine.UI;
using LuaInterface;

namespace LuaFramework {
    public class PanelManager : Manager {
        private Transform parent;

        Transform Parent {
            get {
                if (parent == null) {
                    GameObject go = GameObject.FindWithTag("GuiCamera");
                    if (go != null) parent = go.transform;
                }
                return parent;
            }
        }

        /// <summary>
        /// ������壬������Դ������
        /// </summary>
        /// <param name="type"></param>
        public void CreatePanel(string name, LuaFunction func = null) {
            string assetName=name+"Panel";
            if(Parent.Find(assetName)!=null){if(func!=null)func.Dispose();return;}
            ResManager.LoadPrefab(name,new[]{assetName},new System.Action<UnityEngine.Object[]>(objects=>{
                try{
                    if(!this||objects.Length==0||objects[0]==null)return;
                    var prefab=objects[0] as GameObject;var go=Instantiate(prefab);
                    go.name=assetName;go.layer=LayerMask.NameToLayer("Default");
                    go.transform.SetParent(Parent,false);go.transform.localScale=Vector3.one;go.transform.localPosition=Vector3.zero;
                    RuntimeAssets.Retain(go.transform,prefab);go.AddComponent<LuaBehaviour>();
                    if(func!=null&&func.IsAlive)func.Call(go);
                }finally{if(func!=null)func.Dispose();}
            }));
        }

        /// <summary>
        /// �ر����
        /// </summary>
        /// <param name="name"></param>
        public void ClosePanel(string name) {
            var panelName = name + "Panel";
            var panelObj = Parent.Find(panelName);
            if (panelObj == null) return;
            Destroy(panelObj.gameObject);
        }
    }
}