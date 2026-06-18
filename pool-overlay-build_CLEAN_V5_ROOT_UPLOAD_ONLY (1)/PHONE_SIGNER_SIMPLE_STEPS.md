# Phone signer steps

1. Build in Codemagic.
2. Wait until the build is green/successful.
3. Open the build page.
4. Go to Artifacts.
5. Download `8BallPoolOverlay-unsigned.ipa`.
6. Send it to your phone.
7. Open it in your signing tool.
8. Sign it with your certificate/profile.
9. Install it.

If the signing tool asks for a bundle ID, use:

`com.miniclip.8ballpoolmult`
