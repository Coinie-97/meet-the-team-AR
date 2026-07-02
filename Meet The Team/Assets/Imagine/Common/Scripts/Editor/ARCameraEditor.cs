using UnityEngine;
using UnityEditor;
using Imagine.WebAR;

namespace Imagine.WebAR.Editor
{
    [CustomEditor(typeof(ARCamera))]
    public class ARCameraEditor : UnityEditor.Editor
    {
        ARCamera _target;

        void OnEnable()
        {
            _target = (ARCamera) target;
        }

        public override void OnInspectorGUI()
        {
    #if !IMAGINE_BUILT_IN_RP
            if(_target.useHDR && _target.videoPlaneMode == ARCamera.VideoPlaneMode.NONE)
            {
                EditorGUILayout.HelpBox("HDR only works with VideoPlaneMode.TexturePtr. Your current settings may result in a black screen.", MessageType.Warning);
            }
            if(_target.usePostProcessing && _target.videoPlaneMode == ARCamera.VideoPlaneMode.NONE)
            {
                EditorGUILayout.HelpBox("Post Processing only works with VideoPlaneMode.TexturePtr. Your current settings may result in a black screen.", MessageType.Warning);
            }
    #endif
            DrawDefaultInspector();
        }
    }
}

