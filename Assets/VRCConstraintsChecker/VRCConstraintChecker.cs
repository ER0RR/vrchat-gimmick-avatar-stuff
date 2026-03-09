using UnityEditor;
using UnityEngine;

#if UNITY_EDITOR
[InitializeOnLoad]
public class VRCConstraintChecker : MonoBehaviour
{
    static string messageTitle = "Missing Component Found";
    static string messageText = "You installed an asset that requires VRC Constraints, Please update the VRChat SDK to the latest version.";
    static string messageButton = "OK";

    private const string ConstraintCheckKey = "VRCConstraintCheckDone";

    static VRCConstraintChecker()
    {
        EditorApplication.quitting += ResetConstraintCheckOnRestart;

        if (!EditorPrefs.GetBool(ConstraintCheckKey, false))
            EditorApplication.delayCall += CheckForConstraintComponent;
    }

    private static void CheckForConstraintComponent()
    {
        if (EditorPrefs.GetBool(ConstraintCheckKey, false))
            return;

        EditorPrefs.SetBool(ConstraintCheckKey, true);

        bool componentExists = ComponentExists("VRCAimConstraint");

        if (!componentExists)
        {
            EditorUtility.DisplayDialog(
                messageTitle,
                messageText,
                messageButton
            );
        }
    }

    private static bool ComponentExists(string componentName)
    {
        string[] allScripts = AssetDatabase.FindAssets($"t:MonoScript");

        foreach (string scriptGUID in allScripts)
        {
            string path = AssetDatabase.GUIDToAssetPath(scriptGUID);
            MonoScript script = AssetDatabase.LoadAssetAtPath<MonoScript>(path);

            if (script != null && script.GetClass() != null && script.GetClass().Name == componentName)
                return true;
        }

        return false;
    }

    private static void ResetConstraintCheckOnRestart()
    {
        EditorPrefs.DeleteKey(ConstraintCheckKey);
    }
}
#endif