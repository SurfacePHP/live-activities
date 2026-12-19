# LiveActivities

Android uses an ongoing progress notification. Request notification permission before starting.
Save the returned ID to update or cancel the notification. A dismissed notification cannot be updated.

iOS 17 ActivityKit progress on the Lock Screen and Dynamic Island. Private development package, `composer require surfacephp/live-activities:dev-main`
after registering this repository as a Composer VCS source. Rebuild the native app.

```php
use Surface\LiveActivities\LiveActivities;

LiveActivities::start('Delivery', 0.2);
```

Start from the foreground. Save the returned activity ID, then call `LiveActivities::update($id, 'Arriving', 0.9)` or `LiveActivities::end($id)`. Updates are local, not APNs. Do not put private data on the lock screen. See ios/README.md for required extension and framework packaging.

Run `composer test` for the PHP bridge contract. Native behavior requires a device.
