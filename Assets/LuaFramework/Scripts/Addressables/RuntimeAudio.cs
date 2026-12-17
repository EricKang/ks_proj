using UnityEngine;
using LG;
namespace LuaFramework {
    public static class RuntimeAudio {
        public static string Path(string category,string name) {
            string stem="Assets/LuaFramework/AB_Datas/Sound/"+category+"/"+name;
            string address;foreach(var extension in new[]{".mp3",".wav",".ogg"})if(RuntimeAssets.TryResolve(stem+extension,out address))return address;
            return stem;
        }
        public static GameObject PlayClip(AudioClip clip,Vector3 position,float volume) {
            var go=new GameObject("Audio_"+clip.name);go.transform.position=position;var source=go.AddComponent<AudioSource>();
            RuntimeAssets.RetainAudio(source,clip);source.spatialBlend=1;source.volume=volume;source.clip=clip;source.Play();Object.Destroy(go,clip.length+0.2f);return go;
        }
        public static GameObject PlayOneShot(string category,string name,Vector3 position,float volume) {
            var go=new GameObject("Audio_"+name);
            go.transform.position=position;
            var source=go.AddComponent<AudioSource>();source.spatialBlend=1;
            RuntimeAssets.Load<AudioClip>(source,"play",Path(category,name),clip=>{
                if(!source)return;
                if(GameConfig.SE_KG!=1){Object.Destroy(go);return;}
                source.clip=clip;source.volume=volume;source.Play();
                Object.Destroy(go,clip.length+0.2f);
            },error=>{Debug.LogError(error);if(go)Object.Destroy(go);});
            return go;
        }
    }
}
