package com.kyeill.doodlepad;

import android.app.ActivityManager;
import android.content.Context;
import android.graphics.Rect;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import androidx.activity.OnBackPressedCallback;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;
import java.util.Arrays;

// Kid-proofing that only a real app can do:
// - full screen; a swipe from the edge shows the system bars briefly, then they hide again
// - Back never leaves the app (it only closes the Pictures screen)
// - side-edge swipes are claimed for drawing instead of Android's Back gesture
// - offers to pin the app each time it is opened, which is what blocks the Home swipe.
//   Not on Samsung: there the kids open it inside Samsung Kids, which locks things itself.
public class MainActivity extends BridgeActivity {
  private boolean offeredPin = false;

  @Override
  public void onCreate(Bundle savedInstanceState) {
    registerPlugin(DoodlePlugin.class);
    super.onCreate(savedInstanceState);
    hideSystemBars();

    getOnBackPressedDispatcher().addCallback(this, new OnBackPressedCallback(true) {
      @Override
      public void handleOnBackPressed() {
        if (getBridge() != null) {
          getBridge().getWebView().evaluateJavascript("window.doodleBack && window.doodleBack()", null);
        }
      }
    });

    if (Build.VERSION.SDK_INT >= 29) {
      getWindow().getDecorView().addOnLayoutChangeListener(
          (v, l, t, r, b, ol, ot, or, ob) -> claimEdges(v, r - l, b - t));
    }
  }

  private void claimEdges(View v, int w, int h) {
    int edge = Math.round(48 * getResources().getDisplayMetrics().density);
    v.setSystemGestureExclusionRects(
        Arrays.asList(new Rect(0, 0, edge, h), new Rect(w - edge, 0, w, h)));
  }

  @Override
  public void onWindowFocusChanged(boolean hasFocus) {
    super.onWindowFocusChanged(hasFocus);
    if (!hasFocus) return;
    hideSystemBars();
    offerPin();
  }

  @Override
  public void onStop() {
    super.onStop();
    offeredPin = false;   // offer again the next time it is opened
  }

  private void offerPin() {
    if (offeredPin || "samsung".equalsIgnoreCase(Build.MANUFACTURER)) return;
    offeredPin = true;
    ActivityManager am = (ActivityManager) getSystemService(Context.ACTIVITY_SERVICE);
    if (am.getLockTaskModeState() != ActivityManager.LOCK_TASK_MODE_NONE) return;
    try {
      startLockTask();
    } catch (Exception e) {
      // pinning isn't available here; the app works without it
    }
  }

  private void hideSystemBars() {
    WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
    WindowInsetsControllerCompat bars =
        WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
    bars.hide(WindowInsetsCompat.Type.systemBars());
    bars.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
  }
}
