using System;
using System.Linq;
using Unified.UniversalBlur.Runtime;
using UnityEngine;
using UnityEngine.Rendering.Universal;
using UnityEngine.UI;
using TMPro;

public class Shader_Manager : MonoBehaviour
{

    [Tooltip("Drag your ForwardRendererData here")]
    [SerializeField] private UniversalRendererData RendererData;

    [SerializeField] Vector2 kernelsizeRange = new Vector2(2, 32);


    [SerializeField] Vector2 sampleSpacingRange = new Vector2(0, 2);


    private FragmentRF _fragmentFeature;
    private ComputeRF _computeFeature;

    [SerializeField] Material[] Frag_Mats;
    [SerializeField] Material[] Comp_Mats;


    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        if (RendererData == null)
        {
            Debug.LogWarning("RendererData not assigned!");
            return;
        }

        // Find the UnifiedBlurFeature automatically
        _fragmentFeature = RendererData.rendererFeatures.OfType<FragmentRF>().FirstOrDefault();
        _computeFeature = RendererData.rendererFeatures.OfType<ComputeRF>().FirstOrDefault(); 

        if (_fragmentFeature == null)
            Debug.LogWarning("No UnifiedBlurFeature found in this renderer data.");

        if (_computeFeature == null)
            Debug.LogWarning("No UnifiedBlurFeature found in this renderer data.");

       
    }

    public void changeKernelSize(Slider slid)
    {
       // _blurFeature._kernelSize = Convert.ToInt16(Remap(slid.value, 0, 1, kernelsizeRange.x, kernelsizeRange.y));
    }

    public void changeSampleSpacing(Slider slid)
    {
     //   _blurFeature._sampleSpacing = Remap(slid.value, 0, 1, sampleSpacingRange.x, sampleSpacingRange.y);
    }

    public void changeInfluence(Slider slid)
    {
        float _val = Remap(slid.value, 0, 1,0, 1);
        _fragmentFeature.influence = _val;
        slid.GetComponent<SliderValueRef>().ChangeValue(_val);
        //  _computetFeature._influence = _val;
    }
    
    public void changeShaderType(TMP_Dropdown dd)
    {
        _fragmentFeature.material = Frag_Mats[dd.value];
    }
    private float Remap(float value, float from1, float to1, float from2, float to2)
    {
        return (value - from1) / (to1 - from1) * (to2 - from2) + from2;
    }
}
