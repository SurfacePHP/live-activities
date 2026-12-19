<?php

declare(strict_types=1);

namespace Surface\LiveActivities;

use InvalidArgumentException;
use Surface\Native;
use Surface\NativeRequest;

final class LiveActivities
{
    private static function send(string $op, string $id, string $title, float $progress): NativeRequest
    {
        if (($op !== 'start' && !preg_match('/\A[a-zA-Z0-9_-]{1,128}\z/', $id))
            || trim($title) === '' || strlen($title) > 160 || !is_finite($progress) || $progress < 0 || $progress > 1) {
            throw new InvalidArgumentException('Invalid activity.');
        }
        return Native::request('live_activities', $op, compact('id', 'title', 'progress'));
    }

    public static function start(string $title, float $progress = 0): NativeRequest
    {
        return self::send('start', '', $title, $progress);
    }

    public static function update(string $id, string $title, float $progress): NativeRequest
    {
        return self::send('update', $id, $title, $progress);
    }

    public static function end(string $id): NativeRequest
    {
        return self::send('end', $id, 'Finished', 1);
    }
}
