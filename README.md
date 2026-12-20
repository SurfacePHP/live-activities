<p align="center">
  <a href="https://github.com/SurfacePHP/surface"><img src="docs/banner.svg" alt="SurfacePHP Live Activities" width="100%"></a>
</p>

<p align="center"><strong>ActivityKit progress on iOS and ongoing Android progress notifications</strong></p>

<p align="center">
  <a href="https://packagist.org/packages/surfacephp/live-activities"><img alt="Packagist downloads" src="https://img.shields.io/packagist/dt/surfacephp/live-activities?style=flat-square&amp;logo=packagist"></a>
</p>

<p align="center"><a href="LICENSE">MIT</a> · <a href="https://opencollective.com/surfacephp">Sponsor SurfacePHP</a></p>

Android uses an ongoing progress notification. Request notification permission before starting.
Save the returned ID to update or cancel the notification. A dismissed notification cannot be updated.

iOS 17 ActivityKit progress on the Lock Screen and Dynamic Island.

Install with `composer require surfacephp/live-activities`. Rebuild the native app.

```php
use Surface\LiveActivities\LiveActivities;

LiveActivities::start('Delivery', 0.2);
```

Start from the foreground. Save the returned activity ID, then call `LiveActivities::update($id, 'Arriving', 0.9)` or `LiveActivities::end($id)`. Updates are local, not APNs. Do not put private data on the lock screen. See ios/README.md for required extension and framework packaging.

Run `composer test` for the PHP bridge contract. Native behavior requires a device.
