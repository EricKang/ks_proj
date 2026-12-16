
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;
using UnityEditor;

class CheckPrefab
{
	[MenuItem("Tools/为Text添加脚本")]
	public static void CheckTextFont()
	{
		string[] allPath = AssetDatabase.FindAssets("t:Prefab", new string[] { "Assets/LuaFramework/Prefabs" });
		for (int i = 0; i < allPath.Length; i++)
		{
			string path = AssetDatabase.GUIDToAssetPath(allPath[i]);
			var obj = AssetDatabase.LoadAssetAtPath(path, typeof(GameObject)) as GameObject;
			if (obj != null)
			{
				bool isNeedLoad = false;
				var texts2 = obj.GetComponentsInChildren<Text>(true);
				foreach (var text in texts2)
				{
					if (text.gameObject.GetComponent<TextPartial>() == null)
					{
						Debug.Log("预制体：[" + obj.name + "] 的组件 [" + text.name + "] 需要修改");
						isNeedLoad = true;
					}
				}

				if (isNeedLoad)
				{
					GameObject prefabGameobject = PrefabUtility.InstantiatePrefab(obj) as GameObject;
					var texts = prefabGameobject.GetComponentsInChildren<Text>(true);
					foreach (var text in texts)
					{
						if (text.gameObject.GetComponent<TextPartial>() == null)
						{
							TextPartial tp = text.gameObject.AddComponent<TextPartial>();
							//tp.tex = prefabGameobject.GetComponent<Text>();
						}
					}
					PrefabUtility.ReplacePrefab(prefabGameobject, obj, ReplacePrefabOptions.Default);
					MonoBehaviour.DestroyImmediate(prefabGameobject);
					AssetDatabase.Refresh();
				}


				

			}
		}

		Debug.LogError("执行完毕！");
	}
}


