using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

public class ComputeBlurPass : ScriptableRenderPass
{
    ComputeShader compute;
    int kernel;

    RTHandle tempRT;

    float kernelSize;
    float sampleSpacing;

    public ComputeBlurPass(ComputeShader compute, float kernelSize, float sampleSpacing)
    {
        this.compute = compute;
        this.kernelSize = kernelSize;
        this.sampleSpacing = sampleSpacing;

        renderPassEvent = RenderPassEvent.BeforeRenderingPostProcessing;
        kernel = compute.FindKernel("CSMain");
    }

    public override void OnCameraSetup(CommandBuffer cmd, ref RenderingData renderingData)
    {
        var desc = renderingData.cameraData.cameraTargetDescriptor;
        desc.enableRandomWrite = true;

        RenderingUtils.ReAllocateIfNeeded(ref tempRT, desc, name: "_BlurRT");
    }

    public override void Execute(ScriptableRenderContext context, ref RenderingData renderingData)
    {
        var cmd = CommandBufferPool.Get("Compute Blur");

        var source = renderingData.cameraData.renderer.cameraColorTargetHandle;

        cmd.SetComputeTextureParam(compute, kernel, "_Source", source);
        cmd.SetComputeTextureParam(compute, kernel, "_Result", tempRT);

        cmd.SetComputeFloatParam(compute, "_kernelSize", kernelSize);
        cmd.SetComputeFloatParam(compute, "_sampleSpacing", sampleSpacing);

        Vector2Int size = new Vector2Int(source.rt.width, source.rt.height);
        cmd.SetComputeVectorParam(compute, "_SourceSize", new Vector4(size.x, size.y, 0, 0));

        int groupsX = Mathf.CeilToInt(size.x / 8f);
        int groupsY = Mathf.CeilToInt(size.y / 8f);

        cmd.DispatchCompute(compute, kernel, groupsX, groupsY, 1);

        // Write result back into camera color buffer
        Blitter.BlitCameraTexture(cmd, tempRT, source);

        context.ExecuteCommandBuffer(cmd);
        CommandBufferPool.Release(cmd);
    }
}
