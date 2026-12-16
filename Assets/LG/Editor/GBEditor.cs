using UnityEditor;
using UnityEngine;

public class GBEditor
{
    
    [MenuItem("Tools/Clear PlayerPrefs")]
    private static void ClearPlayerPrefs()
    {
	    //GB.Log("PlayerPrefs Deleted");
        PlayerPrefs.DeleteAll();
    }


    [MenuItem("Tools/ShowPersistFolder")]
    public static void ShowPersistFolder()
    {
        var path = Application.persistentDataPath.Replace(@"/", @"\");
        System.Diagnostics.Process.Start("explorer.exe", "/select," + path);
    }

}

