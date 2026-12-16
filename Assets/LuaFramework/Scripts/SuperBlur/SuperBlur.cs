using UnityEngine;

namespace SuperBlur {

	[RequireComponent (typeof (Camera))]
	[AddComponentMenu ("Effects/Super Blur", -1)]
	public class SuperBlur : SuperBlurBase {

		private RenderTexture rt;
		void OnRenderImage (RenderTexture source, RenderTexture destination) {
			if (captureOneFrame && captureFlag) {
				// Debug.Log("Only render one frame");
				Graphics.Blit (rt, destination);
				return;
			}

			if (blurMaterial == null || UIMaterial == null) return;

			int tw = source.width >> downsample;
			int th = source.height >> downsample;

			rt = RenderTexture.GetTemporary (tw, th, 0, source.format);

			Graphics.Blit (source, rt);

			if (renderMode == RenderMode.Screen) {
				Blur (rt, destination);
			} else if (renderMode == RenderMode.UI) {
				Blur (rt, rt);
				UIMaterial.SetTexture (Uniforms._BackgroundTexture, rt);
				Graphics.Blit (source, destination);
			} else if (renderMode == RenderMode.OnlyUI) {
				Blur (rt, rt);
				UIMaterial.SetTexture (Uniforms._BackgroundTexture, rt);
			}
			if (!captureOneFrame) {
				RenderTexture.ReleaseTemporary (rt);
			} else {
				captureFlag = true;
			}

		}

		private void OnDisable() {
			if (captureOneFrame) {
				RenderTexture.ReleaseTemporary (rt);
			}
		}

	}

	

}