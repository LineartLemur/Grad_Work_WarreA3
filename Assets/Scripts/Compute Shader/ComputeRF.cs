using UnityEngine;
using UnityEngine.Rendering.RenderGraphModule;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.Rendering.RenderGraphModule.Util;
using Unified.UniversalBlur.Runtime.PassData;


public class ComputeRF : ScriptableRendererFeature
{


    public float influence;

    [SerializeField]
    ComputeShader computeShader;

    [Tooltip("The event where to inject the pass.")]
    public RenderPassEvent renderPassEvent = RenderPassEvent.AfterRenderingPostProcessing;

    ComputePass2 m_Pass;

    // Here you can create passes and do the initialization of them. This is called everytime serialization happens.
    public override void Create()
    {
        m_Pass = new ComputePass2();

        // Configures where the render pass should be injected.
        m_Pass.renderPassEvent = renderPassEvent;
    }

    // Here you can inject one or multiple render passes in the renderer.
    // This method is called when setting up the renderer once per-camera.
    public override void AddRenderPasses(ScriptableRenderer renderer, ref RenderingData renderingData)
    {

        m_Pass.Setup(computeShader, influence);
        renderer.EnqueuePass(m_Pass);
    }
}
public class ComputePass2 : ScriptableRenderPass
{
    const string m_PassName = "ComputePass";

    float influence;

    ComputeShader _cs;
    class PassData
    {
        // Compute shader.
        public ComputeShader cs;
        // Buffer handles for the compute buffers.
        public TextureHandle input;
        public TextureHandle output;

        public int width;
        public int height;
    }
    public void Setup(ComputeShader cs, float _influence)
    {
        _cs = cs;
        influence = _influence;

    }

    public override void RecordRenderGraph(RenderGraph renderGraph, ContextContainer frameData)
    {
        
        var resourceData = frameData.Get<UniversalResourceData>();

        var source = resourceData.activeColorTexture;

        var destinationDesc = renderGraph.GetTextureDesc(source);
        destinationDesc.name = $"CameraColor-{m_PassName}";
        destinationDesc.clearBuffer = false;
        destinationDesc.enableRandomWrite = true;
        destinationDesc.msaaSamples = MSAASamples.None;
        TextureHandle destination = renderGraph.CreateTexture(destinationDesc);

        using (var builder = renderGraph.AddComputePass("ComputePass", out PassData passData))
        {

            passData.cs = _cs;
            passData.input = source;
            passData.output = destination;
            passData.width = destinationDesc.width;
            passData.height = destinationDesc.height;

            builder.UseTexture(passData.input, AccessFlags.Read);
            builder.UseTexture(passData.output, AccessFlags.Write);

            builder.SetRenderFunc((PassData data, ComputeGraphContext cgContext) => ExecutePass(data, cgContext));
            //  RenderGraphUtils.BlitMaterialParameters para = new(source, destination, m_BlitMaterial, 0);
            //renderGraph.AddBlitPass(para, passName: m_PassName);
        }

        resourceData.cameraColor = destination;
    }

    // ExecutePass is the render function set in the render graph recordings.
    // This is good practice to avoid using variables outside of the lambda it is called from.
    // It is static to avoid using member variables which could cause unintended behaviour.
    static void ExecutePass(PassData data, ComputeGraphContext cgContext)
    {
        // Attaches the compute buffers.
        cgContext.cmd.SetComputeTextureParam(data.cs, data.cs.FindKernel("CSMain"), "inputData", data.input);
        cgContext.cmd.SetComputeTextureParam(data.cs, data.cs.FindKernel("CSMain"), "outputData", data.output);
        // Dispaches the compute shader with a given kernel as entrypoint.
        // The amount of thread groups determine how many groups to execute of the kernel.
        int groupsX = Mathf.CeilToInt(data.width / 8f);
        int groupsY = Mathf.CeilToInt(data.height / 8f);
        cgContext.cmd.DispatchCompute(data.cs, data.cs.FindKernel("CSMain"), groupsX, groupsY, 1);

    }
}

