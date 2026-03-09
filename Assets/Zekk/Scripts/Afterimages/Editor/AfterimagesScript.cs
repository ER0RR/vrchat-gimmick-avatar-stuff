//Script by Zekk.dev at shop.zekk.dev. All Rights Reserved.

using UnityEngine;
using UnityEditor;
using System.Collections.Generic;
using System.Linq;
using UnityEngine.UIElements;
using Unity.Mathematics;
using UnityEngine.Animations;
using VRC.SDK3.Avatars.Components;
using VRC.SDK3.Dynamics.Constraint.Components;
using VRC.Dynamics;
using System.Collections;
using System;
using VRC.SDKBase.Editor.Validation;
using VRC.SDKBase.Validation.Performance.Stats;

namespace ZekkAfterimageInstaller {
    public class AfterimagesScript : EditorWindow
    {
        private GameObject avatar;
        private GameObject avatarinst;
        private float weight = .5f;
        private int cloneNum = 5;
        private bool CombineSkinnedMeshes = true;
        private bool LinkNonHumanoidBones = false;
        private bool RemovePhysbones = false;
        private bool RemoveContacts = true;
        private float vColRadius = .1f;
        private Vector3 vOffset = Vector3.zero;
        private List<GameObject> globalClones;
        private List<Material> globalMats = new List<Material>();
        private GameObject GarbageCan;
        private bool previewAfterimages = false;
        private GameObject afterimageContainer;
        private GameObject dupeHeadArmature;
        private Vector3? avatarSavedPosition = null;
        private int stencilval = 85;
        private Gradient insideCol = new Gradient();
        private Gradient outsideCol = new Gradient();
        private float insideWidth = -.001f;
        private float outsideWidth = -.0001f;

        [MenuItem("Zekk/Tools/Afterimages Install Script")]
        public static void ShowMyEditor()
        {
            EditorWindow window = GetWindow<AfterimagesScript>();
            window.titleContent = new GUIContent("Afterimages Installer Script");
            window.minSize = new Vector2(600, 600);
            window.maxSize = new Vector2(600, 600);
        }

        void OnGUI()
        {
                if(!AssetDatabase.IsValidFolder("Assets/Zekk/Scripts/Data"))
                {	
                    AssetDatabase.CreateFolder("Assets/Zekk/Scripts", "Data");
                    AssetDatabase.CreateFolder("Assets/Zekk/Scripts/Data", "Afterimages");
                }
                Texture2D banner = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Zekk/Scripts/Afterimages/Resources/Banner.png");
                Rect rect = GUILayoutUtility.GetRect(banner.width/4, 100);
                GUI.DrawTexture(rect, banner);

                GUI.color = new Color(0.5f, 0.1f, 0.5f);
                EditorGUILayout.BeginVertical("box");

                GUI.color = new Color(2f, 2f, 2f);

                GUILayout.Label("Avatar to Add Afterimages to:", EditorStyles.boldLabel);
                avatar = EditorGUILayout.ObjectField("", avatar, typeof(GameObject), true) as GameObject;

                if(avatar != null && globalClones==null){
                    checkForClones();
                }

            if(globalClones==null){
                GUILayout.Label("Avatar to Be Afterimages:", EditorStyles.boldLabel);
                avatarinst = EditorGUILayout.ObjectField("", avatarinst, typeof(GameObject), true) as GameObject;
                EditorGUILayout.Space(20);

                GUILayout.Label("Settings:", EditorStyles.boldLabel);
                
                GUI.color = new Color(2f, 2f, 2f);
                GUILayout.BeginVertical("box");
                EditorGUILayout.BeginHorizontal();
                GUILayout.Label(new GUIContent("Damping Constraint Weight:", "The speed at which your afterimages will attempt to follow your avatar. Higher values will result in a shorter trail."), EditorStyles.boldLabel);
                GUILayout.FlexibleSpace();
                weight = EditorGUILayout.FloatField("", weight);
                EditorGUILayout.EndHorizontal();

                EditorGUILayout.BeginHorizontal();
                GUILayout.Label(new GUIContent("Number of Afterimages:", "The number of afterimage clones. Remember that your avatar will be duplicated this number of times. It is recommended to keep this below 6."), EditorStyles.boldLabel);
                GUILayout.FlexibleSpace();
                cloneNum = EditorGUILayout.IntField("", cloneNum);
                EditorGUILayout.EndHorizontal();

                EditorGUILayout.BeginHorizontal();
                GUILayout.Label(new GUIContent("First Person Camera Transparency Radius:", "In first person, the area inside this radius will fade when close to the camera so that it does not intersect with your vision. You can use the gizmos in the scene to modify this more easily."), EditorStyles.boldLabel);
                GUILayout.FlexibleSpace();
                vColRadius = EditorGUILayout.FloatField("", vColRadius);
                EditorGUILayout.EndHorizontal();


                EditorGUILayout.BeginHorizontal();
                LinkNonHumanoidBones = GUILayout.Toggle(LinkNonHumanoidBones, new GUIContent(" Link Non-Humanoid Bones? (Experimental)", "By default this script only constrains humanoid bones, this setting makes the script link all bones, not just humanoid bones. This setting may make your afterimages look smoother, especially in areas with Physbones, but requires your clone to have an identical armature. There may also be other unexpected complications."));
                EditorGUILayout.EndHorizontal();

                EditorGUILayout.BeginHorizontal();
                RemovePhysbones = GUILayout.Toggle(RemovePhysbones, new GUIContent(" Remove Physbones on Afterimages? (Recommended if linking all bones)", "This setting removes any Physbones on your afterimage clones."));
                EditorGUILayout.EndHorizontal();

                EditorGUILayout.BeginHorizontal();
                RemoveContacts = GUILayout.Toggle(RemoveContacts, new GUIContent(" Remove Contacts on Afterimages?", "This setting removes any contact senders or receivers on your afterimage clones."));
                EditorGUILayout.EndHorizontal();

                EditorGUILayout.BeginHorizontal();
                CombineSkinnedMeshes = GUILayout.Toggle(CombineSkinnedMeshes, new GUIContent(" Combine Skinned Meshes and Materials? (Disable if it causes issues for your model)", "This setting merges all of the meshes and materials on the afterimage clones to improve performance. Disable this if you would like to keep the meshes separate for animation reasons. If you disable this, it is highly recommended to use a tool like D4rk's Avatar Optimizer."));
                EditorGUILayout.EndHorizontal();
                GUILayout.EndVertical();
                GUI.color = new Color(2f, 2f, 2f);

                GUILayout.FlexibleSpace();
                
                EditorGUILayout.HelpBox("WARNING: HITTING INSTALL AFTERIMAGES WILL LIKELY MULTIPLY YOUR AVATARS PERFORMANCE COST BY " + cloneNum + " TIMES. THIS IS NOT FOR AVATARS THAT YOU WILL USE ON A REGULAR BASIS. BY USING THIS TOOL YOU AGREE TO NOT USE THIS AVATAR IN LARGE PUBLIC INSTANCES OR CAUSE PROBLEMS FOR OTHERS. I CAN'T POLICE YOUR USAGE OF THIS TOOL DIRECTLY. BUT I ASK THAT YOU PLEASE RESPECT THIS WARNING. THANK YOU.", MessageType.Error);

                GUI.color = new Color(1f, 1f, 1.5f);
                if(GUILayout.Button("Install Afterimages"))
                {

                    GarbageCan = new GameObject("Garbage Can");

                    try {
                        InstallClones();
                    }
                    catch (Exception e) {
                        Debug.LogError("Exception occurred, Cleaning up. If asked for error details by Zekk, please send the OTHER errors!");
                        Debug.LogException(e);
                        DestroyImmediate(GarbageCan);
                    }

                    DestroyImmediate(GarbageCan);
                }
            }

            if(globalClones!=null){
                avatarinst = null;
                for(int i = 0; i<globalClones.Count; i++)
                {
                    EditorGUILayout.BeginHorizontal();
                    if(globalClones!=null){
                        globalClones[i] = EditorGUILayout.ObjectField( globalClones[i].name, globalClones[i], typeof( GameObject ) ) as GameObject;
                    }
                    if(globalMats[i]==null){
                        globalMats[i] = new Material(Shader.Find("Zekk/AfterimageScript/Clone Shader"));
                        globalMats[i].name = globalClones[i].name + " Mat " + avatar.name;

                        // Save the combined mesh as an asset
                        if(!AssetDatabase.IsValidFolder("Assets/Zekk/Scripts/Data/Afterimages/MatData/"))
                        {	
                            AssetDatabase.CreateFolder("Assets/Zekk/Scripts/Data/Afterimages", "MatData");
                        }
                        string path = "Assets/Zekk/Scripts/Data/Afterimages/MatData/" + avatar.name + " " + globalMats[i].name + ".mat";
                        AssetDatabase.CreateAsset(globalMats[i], path);
                        AssetDatabase.SaveAssets();
                        globalMats[i].renderQueue = 3000 + i;

                    }
                    globalMats[i] = EditorGUILayout.ObjectField(globalMats[i], typeof( Material ) ) as Material;
                    EditorGUILayout.EndHorizontal();
                } 
                

                previewAfterimages = GUILayout.Toggle(previewAfterimages, " Preview Afterimages (moves model in circle)");
                if(previewAfterimages == true){
                    if(avatarSavedPosition == null){
                        avatarSavedPosition = avatar.transform.position;
                    }
                    offsetAfterimages();
                }
                else {
                    if(avatarSavedPosition != null){
                        avatar.transform.position = (Vector3)avatarSavedPosition;
                    }
                    if(previewAfterimages == false && avatarSavedPosition != null){
                        avatarSavedPosition = null;
                    }
                }

                GUI.color = Color.white;
                if(GUILayout.Button("Slot Materials On Clone Meshes")){
                    slotMaterials();
                }

                stencilval = (int)EditorGUILayout.Slider("Stencil Value: ", stencilval, 0, 255);
                insideCol = EditorGUILayout.GradientField(new GUIContent("Inside Color Gradient"), insideCol, true);
                outsideCol = EditorGUILayout.GradientField(new GUIContent("Outline Color Gradient"), outsideCol, true);
                insideWidth = EditorGUILayout.FloatField("Inside Edge Displacement", insideWidth);
                outsideWidth = EditorGUILayout.FloatField("Outline Thickness", outsideWidth);

                for(int i = 0; i < globalMats.Count; i++){
                        globalMats[i].SetInt("_StencilRef", stencilval);
                        if(insideCol!=null){
                            globalMats[i].SetColor("_Col1", (insideCol.Evaluate((float)((float)i/globalMats.Count))));
                        }
                        if(outsideCol!=null){
                            globalMats[i].SetColor("_Col2", (outsideCol.Evaluate((float)((float)i/globalMats.Count))));
                        }
                        globalMats[i].SetFloat("_InlineWidth", insideWidth);
                        globalMats[i].SetFloat("_OutlineWidth", outsideWidth);
                    //}
                }
                
                GUILayout.FlexibleSpace();   
                GUI.color = new Color(1f, .2f, 0f);
                if(GUILayout.Button("REMOVE AFTERIMAGES"))
                {
                    DestroyImmediate(afterimageContainer);
                    Close();
                }
            }

            GUILayout.EndVertical();
            
            GUI.enabled = true;
            GUI.color = Color.cyan;
            GUILayout.BeginVertical("box");
            GUI.color = Color.white;
            GUILayout.Label("Script by Zekk. Support for this product can be found in my Discord Server!", EditorStyles.boldLabel);

            GUILayout.BeginHorizontal();
            GUILayout.BeginVertical(GUILayout.ExpandWidth(false));
                GUILayout.Label("Discord:", EditorStyles.boldLabel, GUILayout.ExpandWidth(false), GUILayout.ExpandHeight(true));
                GUILayout.Label("Store:", EditorStyles.boldLabel, GUILayout.ExpandWidth(false), GUILayout.ExpandHeight(true));
                GUILayout.Label("Youtube:", EditorStyles.boldLabel, GUILayout.ExpandWidth(false), GUILayout.ExpandHeight(true));
                GUILayout.Label("Twitter:", EditorStyles.boldLabel, GUILayout.ExpandWidth(false), GUILayout.ExpandHeight(true));
            GUILayout.EndVertical();

            GUILayout.BeginVertical(); //links
                if (GUILayout.Button("discord.zekk.dev")){
                    Application.OpenURL("https://discord.zekk.dev");
                }
                if (GUILayout.Button("shop.zekk.dev")){
                    Application.OpenURL("https://shop.zekk.dev");
                }
                if (GUILayout.Button("youtube.zekk.dev")){
                    Application.OpenURL("https://youtube.zekk.dev");
                }
                if (GUILayout.Button("twitter.zekk.dev")){
                    Application.OpenURL("https://twitter.zekk.dev");
                }

            GUILayout.EndVertical();
            GUILayout.EndHorizontal();
            GUILayout.EndVertical();
        }

        private void checkForClones(){
            Transform tempt = avatar.transform.Find("Afterimages Container");
            if (tempt != null){ afterimageContainer = tempt.gameObject;}
            if(afterimageContainer != null){
                Transform cloneParent = afterimageContainer.transform.GetChild(0);
                if(cloneParent != null){
                    globalClones = new List<GameObject>{};
                    for (int q = 0; q < cloneParent.childCount; q++)
                    {
                        globalClones.Add(cloneParent.GetChild(q).gameObject);
                        globalMats.Add(null);
                    }
                }
            }
        }

        private void slotMaterials(){
            for(int i = 0; i < globalClones.Count; i++){
                SkinnedMeshRenderer[] smr = globalClones[i].GetComponentsInChildren<SkinnedMeshRenderer>();
                foreach(SkinnedMeshRenderer mr in smr){
                        Material[] tmat = new Material[mr.sharedMaterials.Length];
                        //tmat[] = globalMats[i]; 
                        Array.Fill(tmat, globalMats[i]);
                        mr.sharedMaterials = tmat;
                }
            }
        }

        private void offsetAfterimages(){
            avatar.transform.position = (Vector3)avatarSavedPosition + new Vector3((Mathf.Cos(Time.time*4))*.3f, (Mathf.Sin(Time.time*4))*.3f, 0);
            Repaint();
        }
        private void OnSceneGUI(SceneView sceneView){
            Handles.color = Color.red;
            if(avatarinst!=null){
                Animator mAnim  = avatarinst.gameObject.GetComponent<Animator>();
                if(mAnim != null){
                    Transform headbone = mAnim.GetBoneTransform(HumanBodyBones.Head);
                    if(vOffset == Vector3.zero){
                        vOffset = headbone.position;
                    }
                    vOffset = Handles.PositionHandle(vOffset, Quaternion.identity);
                    vColRadius = Handles.RadiusHandle(Quaternion.identity, vOffset, vColRadius);
                    Repaint();
                }
            }
        }

        //This is the most disgusting code that I think I have ever written. Looking at it makes me barf in my mouth a little. But I am too lazy to refactor it.
        void InstallClones(){
                GameObject avaHolder = avatar;
                GameObject cloneHolder = avatarinst;

                List<GameObject> cloneList = new List<GameObject>();
                GameObject bakedClone;

                if(CombineSkinnedMeshes){
                    bakedClone = combineSkinnedMeshes(avatarinst);
                }
                else {
                    bakedClone = Instantiate(avatarinst);
                }
                bakedClone.transform.SetParent(GarbageCan.transform);

                //Color vertexes in radius
                bakedClone = colorVerticiesInRadius(bakedClone);

                if(RemovePhysbones == true){
                    VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBone[] physBones = bakedClone.GetComponentsInChildren<VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBone>();
                    foreach(VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBone p in physBones){
                        DestroyImmediate(p);
                    }
                    VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBoneCollider[] physBoneColliders = bakedClone.GetComponentsInChildren<VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBoneCollider>();
                    foreach(VRC.SDK3.Dynamics.PhysBone.Components.VRCPhysBoneCollider p in physBoneColliders){
                        DestroyImmediate(p);
                    }
                }

                if(RemoveContacts == true){
                    VRC.SDK3.Dynamics.Contact.Components.VRCContactSender[] senders = bakedClone.GetComponentsInChildren<VRC.SDK3.Dynamics.Contact.Components.VRCContactSender>();
                    foreach(VRC.SDK3.Dynamics.Contact.Components.VRCContactSender p in senders){
                        DestroyImmediate(p);
                    }
                    VRC.SDK3.Dynamics.Contact.Components.VRCContactReceiver[] receivers = bakedClone.GetComponentsInChildren<VRC.SDK3.Dynamics.Contact.Components.VRCContactReceiver>();
                    foreach(VRC.SDK3.Dynamics.Contact.Components.VRCContactReceiver p in receivers){
                        DestroyImmediate(p);
                    }
                }

                //Instantiate x clones
                for(int i = 0; i < cloneNum; i++){
                    GameObject c = Instantiate(bakedClone);
                    cloneList.Add(c);
                    c.transform.SetParent(GarbageCan.transform);
                    cloneList[i].name = "Clone " + i;
                }
                

                
                //Create nice hierarchy setup.
                afterimageContainer = new GameObject("Afterimages Container");
                afterimageContainer.transform.SetParent(avatar.transform);
                GameObject cloneContainer = new GameObject("Clone World Constraint");
                GameObject WCS = new GameObject("World Constraint Source");
                Transform cloneContainerTransform = cloneContainer.transform;
                Transform WCSTransform = WCS.transform;
                cloneContainerTransform.SetParent(afterimageContainer.transform);
                WCSTransform.SetParent(afterimageContainer.transform);

                //Create world constraint
                if (cloneContainerTransform != null && WCSTransform != null)
                {
                    VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint cloneContainerConstraint = cloneContainerTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint;
                    if (cloneContainerConstraint != null){
                            VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                            cloneContainerConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(WCSTransform, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));

                            cloneContainerConstraint.Locked = true;
                            cloneContainerConstraint.IsActive = true;
                            cloneContainerConstraint.FreezeToWorld = true;
                    }
                }

                Animator avatarAnim = avatar.gameObject.GetComponent<Animator>();
                Animator cloneAnim  = bakedClone.gameObject.GetComponent<Animator>();
                if(LinkNonHumanoidBones == true){
                    Transform avatarHead = avatarAnim.GetBoneTransform(HumanBodyBones.Head);
                    Transform avatarNeck = avatarAnim.GetBoneTransform(HumanBodyBones.Neck);
                    Transform cloneHead = cloneAnim.GetBoneTransform(HumanBodyBones.Head);
                    Transform headBoneCopy = Instantiate(cloneHead).transform;
                    headBoneCopy.SetParent(cloneContainerTransform);
                    Transform[] avatarHeadChildren = avatarHead.GetComponentsInChildren<Transform>();
                    Transform[] copyHeadChildren = headBoneCopy.GetComponentsInChildren<Transform>();

                    for (int i = 0; i < copyHeadChildren.Length; i++)
                    {
                        
                        Transform avatarBoneTransform = avatarHeadChildren[i];
                        Transform cloneBoneTransform = copyHeadChildren[i];
                        if (cloneBoneTransform != null)
                        {
                            if(i>0){
                                VRC.SDK3.Dynamics.Constraint.Components.VRCRotationConstraint cloneConstraint = cloneBoneTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCRotationConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCRotationConstraint;
                                if (cloneConstraint != null && cloneBoneTransform !=null){
                                        VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(avatarBoneTransform, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));

                                        cloneConstraint.SolveInLocalSpace = true;
                                        cloneConstraint.Locked = true;
                                        cloneConstraint.IsActive = true;
                                }
                            }
                            else {
                                VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint cloneConstraint = cloneBoneTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint;
                                if (cloneConstraint != null && cloneBoneTransform !=null){
                                        VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(avatarBoneTransform, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));

                                        cloneConstraint.Locked = true;
                                        cloneConstraint.IsActive = true;
                                }
                                VRC.SDK3.Dynamics.Constraint.Components.VRCScaleConstraint cloneConstraint2 = cloneBoneTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCScaleConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCScaleConstraint;
                                if (cloneConstraint2 != null && cloneBoneTransform !=null){
                                        VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                                        cloneConstraint2.Sources.Add(new VRC.Dynamics.VRCConstraintSource(avatarNeck, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));

                                        cloneConstraint2.Locked = true;
                                        cloneConstraint2.IsActive = true;
                                }
                            }
                        }
                    }

                    dupeHeadArmature = headBoneCopy.gameObject;
                }
                DestroyImmediate(bakedClone);
                
                //For each clone, loop over each humanoid bone, and add constraints connecting it to the previous avatar/clone.
                foreach(GameObject cclone in cloneList){
                    avatarinst = cclone;

                    GameObject boneContainer = new GameObject("Bone Container");
                    boneContainer.transform.SetParent(avatarinst.transform);

                    avatarAnim = avatar.gameObject.GetComponent<Animator>();
                    cloneAnim  = avatarinst.gameObject.GetComponent<Animator>();

                    if(LinkNonHumanoidBones == false){
                        for (int i = 0; i < (int)HumanBodyBones.LastBone; i++)
                        {
                            HumanBodyBones bone = (HumanBodyBones)i;
                            Transform avatarBoneTransform = avatarAnim.GetBoneTransform(bone);
                            Transform cloneBoneTransform = cloneAnim.GetBoneTransform(bone);
                            if (avatarBoneTransform != null)
                            {
                                VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint cloneConstraint = cloneBoneTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint;
                                if (cloneConstraint != null && cloneBoneTransform !=null){
                                        VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(cloneBoneTransform, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(avatarBoneTransform, weight, new Vector3(0,0,0), new Vector3(0,0,0)));

                                        cloneConstraint.Locked = true;
                                        cloneConstraint.IsActive = true;
                                }

                                //Pull bones out of hierarchy and into a flat structure to prevent compounding movement.
                                cloneBoneTransform.SetParent(boneContainer.transform);
                            }
                        }
                    }
                    if(LinkNonHumanoidBones == true){
                        Transform avatarHips = avatarAnim.GetBoneTransform(HumanBodyBones.Hips);
                        Transform cloneHips = cloneAnim.GetBoneTransform(HumanBodyBones.Hips);
                        Transform avatarHead = avatarAnim.GetBoneTransform(HumanBodyBones.Head);

                        Transform[] avatarBoneArray = avatarHips.GetComponentsInChildren<Transform>();
                        Transform[] cloneBoneArray = cloneHips.GetComponentsInChildren<Transform>();
                        Transform[] avatarHeadBoneArray = avatarHead.GetComponentsInChildren<Transform>();
                        Transform[] avatarDupeHeadBoneArray = dupeHeadArmature.transform.GetComponentsInChildren<Transform>();
                        
                        if(avatarBoneArray.Length != cloneBoneArray.Length){
                            DestroyImmediate(GarbageCan);
                            throw new Exception("Clone and avatar have different armatures.");
                        };


                        for (int i = 0; i < avatarBoneArray.Length; i++)
                        {
                            Transform avatarBoneTransform = avatarBoneArray[i];
                            Transform cloneBoneTransform = cloneBoneArray[i];


                            //Debug.Log(avatarDupeHeadBoneArray);
                            if(cloneList.First()==cclone){
                                if(ArrayUtility.IndexOf(avatarHeadBoneArray, avatarBoneTransform)!=-1){
                                    int index = ArrayUtility.IndexOf(avatarHeadBoneArray, avatarBoneTransform);
                                    //Debug.Log(index);
                                    if(avatarDupeHeadBoneArray.Length >= index){
                                        avatarBoneTransform = avatarDupeHeadBoneArray[index];
                                    }
                                }
                            }


                            if (avatarBoneTransform != null)
                            {
                                VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint cloneConstraint = cloneBoneTransform.gameObject.AddComponent(typeof(VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint)) as VRC.SDK3.Dynamics.Constraint.Components.VRCParentConstraint;
                                if (cloneConstraint != null && cloneBoneTransform !=null){
                                        VRC.Dynamics.VRCConstraintSourceKeyableList t = new VRC.Dynamics.VRCConstraintSourceKeyableList();
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(cloneBoneTransform, 1f, new Vector3(0,0,0), new Vector3(0,0,0)));
                                        cloneConstraint.Sources.Add(new VRC.Dynamics.VRCConstraintSource(avatarBoneTransform, weight, new Vector3(0,0,0), new Vector3(0,0,0)));

                                        cloneConstraint.Locked = true;
                                        cloneConstraint.IsActive = true;
                                }

                                //Pull bones out of hierarchy and into a flat structure to prevent compounding movement.
                                if(cloneList.First()!=cclone){
                                    avatarBoneTransform.SetParent(avatar.transform.Find("Bone Container"));
                                }
                                if(cloneList.Last()==cclone){
                                    cloneBoneTransform.SetParent(boneContainer.transform);
                                }
                            }
                        }
                    }

                    avatar = cclone;
                }

                //Strip any animators, pipelinemanagers, or avatar descriptors that might be on the clones.
                foreach(GameObject cclone in cloneList){
                    cclone.transform.SetParent(cloneContainerTransform);
                    DestroyImmediate(cclone.GetComponent<VRC.Core.PipelineManager>());
                    DestroyImmediate(cclone.GetComponent<VRC.SDK3.Avatars.Components.VRCAvatarDescriptor>());
                    DestroyImmediate(cclone.GetComponent<Animator>());
                }

                avatar = avaHolder;
                avatarinst = cloneHolder;
                globalClones = cloneList;

                foreach(GameObject gclone in globalClones){
                    globalMats.Add(null);
                }
        }

        GameObject combineSkinnedMeshes(GameObject originObject){
        // Debug.Log(originObject);
            GameObject selectedObject = Instantiate(originObject);
            //Debug.Log(selectedObject);
            selectedObject.transform.SetParent(GarbageCan.transform);

            selectedObject.SetActive(true);

            SkinnedMeshRenderer[] meshRenderers = selectedObject.GetComponentsInChildren<SkinnedMeshRenderer>(true);

            // if (meshRenderers.Length < 2)
            // {
            //     Debug.Log("No Skinned Meshes to combine.");
            //     // Material[] m = new Material[1];
            //     // meshRenderers[0].materials = m;
            //     return selectedObject;
            // }

            selectedObject.transform.localScale = new Vector3(1,1,1);
            selectedObject.transform.position = new Vector3(0,0,0);
            selectedObject.transform.rotation = new Quaternion();

            Transform rootbone = meshRenderers[0].rootBone;
            Transform[] bones = meshRenderers[0].bones;
            Matrix4x4[] bindPoses = new Matrix4x4[bones.Length];

            // Correct bind poses for combined mesh
            for (int i = 0; i < bones.Length; i++)
            {
                if(bones[i]!=null){
                    bindPoses[i] = bones[i].worldToLocalMatrix * selectedObject.transform.localToWorldMatrix;
                }
            }
            

            CombineInstance[] combineInstances = new CombineInstance[meshRenderers.Length];
            Material[] materials = new Material[1];

            Vector3[] combinedVertices = new Vector3[0];
            Vector3[] combinedNormals = new Vector3[0];
            Vector4[] combinedTangents = new Vector4[0];
            BoneWeight[] combinedBoneWeights = new BoneWeight[0];
            int[] combinedTriangles = new int[0];

            for (int i = 0; i < meshRenderers.Length; i++)
            {

                if(meshRenderers[i].gameObject.activeSelf==false){
                    DestroyImmediate(meshRenderers[i].gameObject);
                    continue;
                }

                Mesh mesh = meshRenderers[i].sharedMesh;
                Matrix4x4 localToWorld = meshRenderers[i].transform.localToWorldMatrix;
                Matrix4x4 worldToLocal = meshRenderers[i].transform.worldToLocalMatrix;

                if(mesh==null){
                    DestroyImmediate(meshRenderers[i].gameObject);
                    continue;
                }


                Vector3[] vertices = mesh.vertices;
                Vector3[] normals = mesh.normals;
                Vector4[] tangents = mesh.tangents;
                BoneWeight[] boneWeights = mesh.boneWeights;
                int[] triangles = mesh.triangles;

                // Apply rotation correction
                for (int j = 0; j < vertices.Length; j++)
                {
                    vertices[j] = localToWorld.MultiplyPoint3x4(vertices[j]);
                    normals[j] = localToWorld.MultiplyVector(normals[j]);
                }

                System.Array.Resize(ref combinedVertices, combinedVertices.Length + vertices.Length);
                System.Array.Resize(ref combinedNormals, combinedNormals.Length + normals.Length);
                System.Array.Resize(ref combinedTangents, combinedTangents.Length + tangents.Length);
                System.Array.Resize(ref combinedBoneWeights, combinedBoneWeights.Length + boneWeights.Length);
                System.Array.Resize(ref combinedTriangles, combinedTriangles.Length + triangles.Length);

                System.Array.Copy(vertices, 0, combinedVertices, combinedVertices.Length - vertices.Length, vertices.Length);
                System.Array.Copy(normals, 0, combinedNormals, combinedNormals.Length - normals.Length, normals.Length);
                System.Array.Copy(tangents, 0, combinedTangents, combinedTangents.Length - tangents.Length, tangents.Length);
                System.Array.Copy(boneWeights, 0, combinedBoneWeights, combinedBoneWeights.Length - boneWeights.Length, boneWeights.Length);

                for (int j = 0; j < triangles.Length; j++)
                {
                    triangles[j] = triangles[j] + (combinedVertices.Length - vertices.Length);
                }

                System.Array.Copy(triangles, 0, combinedTriangles, combinedTriangles.Length - triangles.Length, triangles.Length);

                DestroyImmediate(meshRenderers[i].gameObject);
            }

            Mesh combinedMesh = new Mesh();

            //If over 64k verts, make index buffer bigger.
            if(combinedVertices.Length > 64000){
                combinedMesh.indexFormat = UnityEngine.Rendering.IndexFormat.UInt32;
            }
            combinedMesh.vertices = combinedVertices;
            combinedMesh.normals = combinedNormals;
            combinedMesh.tangents = combinedTangents;
            combinedMesh.boneWeights = combinedBoneWeights;
            combinedMesh.triangles = combinedTriangles;
            combinedMesh.bindposes = bindPoses;

            GameObject combinedObject = new GameObject("Combined Mesh");
            SkinnedMeshRenderer combinedRenderer = combinedObject.AddComponent<SkinnedMeshRenderer>();
            combinedRenderer.sharedMesh = combinedMesh;
            combinedRenderer.sharedMaterials = materials;
            combinedRenderer.bones = bones;
            combinedRenderer.rootBone = rootbone;

            // Save the combined mesh as an asset
            if(!AssetDatabase.IsValidFolder("Assets/Zekk/Scripts/Data/Afterimages/MeshData/"))
            {	
                AssetDatabase.CreateFolder("Assets/Zekk/Scripts/Data/Afterimages", "MeshData");
            }
            string path = "Assets/Zekk/Scripts/Data/Afterimages/MeshData/" + avatar.name + " " + originObject.name + "CombinedMesh.asset";
            AssetDatabase.CreateAsset(combinedMesh, path);
            AssetDatabase.SaveAssets();

            combinedObject.transform.SetParent(selectedObject.transform);
            selectedObject.transform.position = originObject.transform.position;
            selectedObject.transform.rotation = originObject.transform.rotation;
            selectedObject.transform.localScale = originObject.transform.localScale;
            return selectedObject;
        }

        GameObject colorVerticiesInRadius(GameObject originObject){
            GameObject selectedObject = Instantiate(originObject);
            selectedObject.transform.SetParent(GarbageCan.transform);
            selectedObject.SetActive(true);

            SkinnedMeshRenderer[] meshRenderers = selectedObject.GetComponentsInChildren<SkinnedMeshRenderer>(true);
            Animator cloneAnim  = avatarinst.gameObject.GetComponent<Animator>();
            Transform headbone = cloneAnim.GetBoneTransform(HumanBodyBones.Head);

            for (int i = 0; i < meshRenderers.Length; i++)
            {
                Mesh mesh = Instantiate(meshRenderers[i].sharedMesh);
                Vector3[] vertices = mesh.vertices;
                Color[] colors = new Color[vertices.Length];
                Matrix4x4 localToWorld = meshRenderers[i].transform.localToWorldMatrix;

                for(int j = 0; j < vertices.Length; j++){
                    if(Vector3.Distance(localToWorld.MultiplyPoint3x4(vertices[j]), vOffset)<vColRadius){
                            colors[j] = new Color(1,0,0,0);
                    }
                    else {
                        colors[j] = new Color(0,0,0,1);
                    }
                }

                mesh.colors = colors;

                if(!AssetDatabase.IsValidFolder("Assets/Zekk/Scripts/Data/Afterimages/MeshData/"))
                {	
                    AssetDatabase.CreateFolder("Assets/Zekk/Scripts/Data/Afterimages", "MeshData");
                }
                string path = "Assets/Zekk/Scripts/Data/Afterimages/MeshData/" + mesh.name + " " + avatar.name + " Recolored.asset";
                AssetDatabase.CreateAsset(mesh, path);
                AssetDatabase.SaveAssets();
                meshRenderers[i].sharedMesh = mesh;
            }

            DestroyImmediate(originObject);
            return selectedObject;
        }

        private void OnEnable()
        {
            SceneView.duringSceneGui += OnSceneGUI;
        }

        private void OnDisable()
        {
            SceneView.duringSceneGui -= OnSceneGUI;
            if(avatarSavedPosition != null){
                avatar.transform.position = (Vector3)avatarSavedPosition;
            }
        }


    }
}