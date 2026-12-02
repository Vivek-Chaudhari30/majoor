
---

## Install (first time)

1. **Download** `Majoor-vX.Y.Z.dmg` below, open it and drag **Majoor** onto **Applications**.

   <img src="https://raw.githubusercontent.com/Vivek-Chaudhari30/my_majoor/main/site/public/install/1-drag-to-applications.png" width="420" alt="Drag Majoor onto Applications">

2. **Open Majoor.** macOS says *“Majoor” Not Opened*, because the app isn't notarized by Apple yet. Click **Done** (not Move to Trash).

   <img src="https://raw.githubusercontent.com/Vivek-Chaudhari30/my_majoor/main/site/public/install/2-not-opened-click-done.png" width="240" alt="“Majoor” Not Opened dialog, click Done">

3. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway** next to *“Majoor” was blocked*.

   <img src="https://raw.githubusercontent.com/Vivek-Chaudhari30/my_majoor/main/site/public/install/3-privacy-security-open-anyway.png" width="420" alt="Privacy & Security, click Open Anyway">

4. Click **Open Anyway** again and confirm with your password or Touch ID. ⚠️ The blue button there is *Move to Trash*, so pick the grey **Open Anyway**.

   <img src="https://raw.githubusercontent.com/Vivek-Chaudhari30/my_majoor/main/site/public/install/4-confirm-open-anyway.png" width="240" alt="Open “Majoor”? dialog, click Open Anyway">

That's a one-time step. After it, Majoor opens normally and updates itself.

Terminal alternative: `xattr -dr com.apple.quarantine /Applications/Majoor.app`, then open Majoor.

**No OpenAI key? No problem.** Every notch feature works without one. On the key step of onboarding, click **Skip, no voice for now**.

Full guide with troubleshooting: https://majoor.vercel.app/docs/install
