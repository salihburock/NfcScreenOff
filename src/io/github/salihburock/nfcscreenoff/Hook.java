package io.github.salihburock.nfcscreenoff;

import java.io.File;

import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

// Card Emulator Pro's screen-off hook, redone for Android 17 where
// MSG_APPLY_SCREEN_STATE and the ScreenStateHelper constants got inlined.
public class Hook implements IXposedHookLoadPackage {
    private static final String TAG = "NfcScreenOff: ";
    private static final int MSG_APPLY_SCREEN_STATE = 16;
    private static final int ON_LOCKED = 4;
    private static final int ON_UNLOCKED = 8;
    private static final File TOGGLE = new File("/data/nfc/enable_nfc_screen_off");

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) {
        if (!"com.android.nfc".equals(lpparam.packageName)) return;
        ClassLoader cl = lpparam.classLoader;

        try {
            XposedHelpers.findAndHookMethod("com.android.nfc.NfcService", cl, "sendMessage",
                    int.class, Object.class, new XC_MethodHook() {
                        @Override
                        protected void beforeHookedMethod(MethodHookParam p) {
                            if ((Integer) p.args[0] == MSG_APPLY_SCREEN_STATE
                                    && p.args[1] instanceof Integer
                                    && (Integer) p.args[1] < ON_LOCKED && TOGGLE.exists()) {
                                p.args[1] = ON_UNLOCKED;
                            }
                        }
                    });

            XposedHelpers.findAndHookMethod("com.android.nfc.NfcService$ApplyRoutingTask", cl,
                    "doInBackground", Integer[].class, new XC_MethodHook() {
                        @Override
                        protected void beforeHookedMethod(MethodHookParam p) {
                            Integer[] s = (Integer[]) p.args[0];
                            if (s != null && s.length > 0 && s[0] != null
                                    && s[0] < ON_LOCKED && TOGGLE.exists()) {
                                s[0] = ON_UNLOCKED;
                            }
                        }
                    });
            XposedBridge.log(TAG + "hooked");
        } catch (Throwable t) {
            XposedBridge.log(TAG + "hook failed");
            XposedBridge.log(t);
        }
    }
}
