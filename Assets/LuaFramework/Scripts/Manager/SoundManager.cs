using UnityEngine;
namespace LuaFramework {
    public class SoundManager:Manager {
        AudioSource source;
        AudioSource Source {get{if(!source)source=GetComponent<AudioSource>();if(!source)source=gameObject.AddComponent<AudioSource>();return source;}}
        public AudioClip LoadAudioClip(string path){return RuntimeAssets.GetCached<AudioClip>(path);}
        public bool CanPlayBackSound(){return PlayerPrefs.GetInt(AppConst.AppPrefix+"BackSound",1)==1;}
        public bool CanPlaySoundEffect(){return PlayerPrefs.GetInt(AppConst.AppPrefix+"SoundEffect",1)==1;}
        public void PlayBacksound(string name,bool canPlay) {
            if(!canPlay){StopBackground();return;}
            if(Source.clip&&name.Contains(Source.clip.name))return;
            RuntimeAssets.Load<AudioClip>(this,"framework-bgm",name,clip=>{Source.clip=clip;Source.loop=true;Source.Play();});
        }
        public void PlayBacksoundAB(string bundle,string asset,bool loop,bool canPlay) {
            if(!canPlay){StopBackground();return;}
            RuntimeAssets.Load<AudioClip>(this,"framework-bgm",RuntimeLegacyResources.Key(bundle,asset),clip=>{Source.clip=clip;Source.loop=loop;Source.Play();});
        }
        void StopBackground(){Source.Stop();Source.clip=null;RuntimeAssets.Cancel(this,"framework-bgm");}
        public void Play(AudioClip clip,Vector3 position){if(CanPlaySoundEffect()&&clip)RuntimeAudio.PlayClip(clip,position,1);}
    }
}
