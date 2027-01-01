<p align="center">
  <a href="https://github.com/SurfacePHP/surface"><img src="docs/banner.svg" alt="SurfacePHP Live Activities" width="100%"></a>
</p>

<p align="center"><strong>ActivityKit progress on iOS and ongoing Android progress notifications</strong></p>

<p align="center"><a href="LICENSE">MIT</a> · <a href="https://opencollective.com/surfacephp">Sponsor SurfacePHP</a></p>

Android uses an ongoing progress notification. Request notification permission before starting.
Save the returned ID to update or cancel the notification. A dismissed notification cannot be updated.

iOS 17 ActivityKit progress on the Lock Screen and Dynamic Island.

With the private catalog configured, run `surface plugin add live-activities`
in the project and rebuild the native app.

```php
use Surface\LiveActivities\LiveActivities;

LiveActivities::start('Delivery', 0.2)->then($saveId, $onError);
```

Start from the foreground. Save the returned activity ID, then call `LiveActivities::update($id, 'Arriving', 0.9)` or `LiveActivities::end($id)`. Updates are local, not APNs. Do not put private data on the lock screen. See ios/README.md for required extension and framework packaging.

## Migration to 1.0.0

Use a custom mobile build. Retain each ID as an opaque string. Progress
must be finite and between 0 and 1. Empty titles and titles over 160 UTF-8
bytes fail in PHP. On Android handle `notifications_disabled` before starting
and `invalid_activity` after dismissal. Start a new activity only on request.
Desktop platforms have no mobile activity surface.

On iOS check `missing_framework` and `invalid_framework` against the signed
app. `disabled` means the user has not enabled Live Activities. `not_found`
indicates the activity has already ended; `invalid_activity` means the bridge
returned a missing or mismatched ID. After `activity_timeout` (30 seconds)
or `host_closed` the provider may have applied the update. Check the Lock
Screen before requesting another start. Rebuild the framework and extension
along with the host.

Run `composer test` for the PHP bridge contract. The `panels` example checks
the visible notification, progress from 25 to 75 percent, ID reuse and removal.
