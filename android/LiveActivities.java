package dev.surfacephp.plugins.liveactivities;

import android.app.*;
import android.content.Intent;
import android.service.notification.StatusBarNotification;
import dev.surfacephp.app.SurfacePlugin;
import java.util.UUID;
import java.util.function.Consumer;
import org.json.*;

public final class LiveActivities implements SurfacePlugin {
    private static final String CHANNEL = "surface-live";

    private Object perform(Activity host, String op, JSONObject args) throws JSONException {
        NotificationManager manager = host.getSystemService(NotificationManager.class);
        String id = "start".equals(op) ? UUID.randomUUID().toString() : args.getString("id");
        if (!id.matches("[a-f0-9-]{36}")) throw new IllegalArgumentException();
        String tag = CHANNEL + ":" + id;
        if ("end".equals(op)) {
            manager.cancel(tag, 1);
            return id;
        }
        if ("update".equals(op)) {
            boolean found = false;
            for (StatusBarNotification entry : manager.getActiveNotifications()) {
                if (tag.equals(entry.getTag())) found = true;
            }
            if (!found) throw new IllegalArgumentException();
        } else if (!"start".equals(op)) throw new IllegalArgumentException();
        manager.createNotificationChannel(new NotificationChannel(CHANNEL, "Progress", NotificationManager.IMPORTANCE_LOW));
        if (!manager.areNotificationsEnabled() ||
                manager.getNotificationChannel(CHANNEL).getImportance() == NotificationManager.IMPORTANCE_NONE) {
            throw new SecurityException();
        }
        String title = args.getString("title");
        double progress = args.getDouble("progress");
        if (title.trim().isEmpty() || title.length() > 160 || !Double.isFinite(progress)
                || progress < 0 || progress > 1) throw new IllegalArgumentException();
        Notification.Builder builder = new Notification.Builder(host, CHANNEL)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setCategory(Notification.CATEGORY_PROGRESS).setContentTitle(title)
            .setOngoing(true).setOnlyAlertOnce(true).setProgress(100, (int)Math.round(progress * 100), false);
        Intent launch = host.getPackageManager().getLaunchIntentForPackage(host.getPackageName());
        if (launch != null) builder.setContentIntent(PendingIntent.getActivity(host, 0, launch, PendingIntent.FLAG_IMMUTABLE));
        manager.notify(tag, 1, builder.build());
        return id;
    }

    @Override public void call(Activity host, String op, JSONObject args, Consumer<JSONObject> done) {
        JSONObject response;
        try {
            response = new JSONObject().put("ok", true).put("value", perform(host, op, args));
        } catch (Exception error) {
            try {
                response = new JSONObject().put("ok", false).put("error",
                    error instanceof SecurityException ? "notifications_disabled" : "invalid_activity");
            } catch (JSONException impossible) { throw new AssertionError(impossible); }
        }
        done.accept(response);
    }
}
