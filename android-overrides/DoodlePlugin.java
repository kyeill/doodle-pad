package com.kyeill.doodlepad;

import android.content.ClipData;
import android.content.Intent;
import android.net.Uri;
import android.util.Base64;
import androidx.core.content.FileProvider;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import java.io.File;
import java.io.FileOutputStream;

// What app.js can ask Android for: Capacitor.Plugins.Doodle.share(...) and .version()
@CapacitorPlugin(name = "Doodle")
public class DoodlePlugin extends Plugin {
  @PluginMethod
  public void version(PluginCall call) {
    try {
      JSObject out = new JSObject();
      out.put("version", getContext().getPackageManager()
          .getPackageInfo(getContext().getPackageName(), 0).versionName);
      call.resolve(out);
    } catch (Exception e) {
      call.reject(e.toString());
    }
  }

  // Opens Android's share sheet with one PNG. data = base64, no "data:" prefix.
  @PluginMethod
  public void share(PluginCall call) {
    try {
      File dir = new File(getContext().getCacheDir(), "share");
      dir.mkdirs();
      File[] old = dir.listFiles();
      if (old != null) for (File f : old) f.delete();
      File file = new File(dir, new File(call.getString("name", "drawing.png")).getName());
      try (FileOutputStream out = new FileOutputStream(file)) {
        out.write(Base64.decode(call.getString("data", ""), Base64.DEFAULT));
      }
      Uri uri = FileProvider.getUriForFile(
          getContext(), getContext().getPackageName() + ".fileprovider", file);
      Intent send = new Intent(Intent.ACTION_SEND)
          .setType("image/png")
          .putExtra(Intent.EXTRA_STREAM, uri)
          .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
      send.setClipData(ClipData.newRawUri("", uri));
      getActivity().startActivity(Intent.createChooser(send, null));
      call.resolve();
    } catch (Exception e) {
      call.reject(e.toString());
    }
  }
}
