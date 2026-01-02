using UnityEngine;

[ExecuteInEditMode]
[RequireComponent(typeof(Camera))]
public class ProteanCloudsFX : MonoBehaviour
{
    public Material material;
    void OnRenderImage(RenderTexture src, RenderTexture dst)
    {
        if (material != null)
            Graphics.Blit(src, dst, material);
        else
            Graphics.Blit(src, dst);
    }
}