#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using System.IO;

public static class ValoriaProjectSetup
{
    [MenuItem("MANSOURI CITY/Setup First Playable Scene")]
    public static void Setup()
    {
        const string folder = "Assets/Scenes";
        if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var bootstrap = new GameObject("VALORIA BOOTSTRAP");
        bootstrap.AddComponent<ValoriaBootstrap>();
        EditorSceneManager.SaveScene(scene, folder + "/Valoria_Westside.unity");
        EditorBuildSettings.scenes = new[]
        {
            new EditorBuildSettingsScene(folder + "/Valoria_Westside.unity", true)
        };
        AssetDatabase.Refresh();
        EditorUtility.DisplayDialog("MANSOURI CITY", "WESTSIDE scene created. Press Play to test.", "OK");
    }
}
#endif
