<?php

declare(strict_types=1);

use Surface\LiveActivities\LiveActivities;

require ($argv[1] ?? dirname(__DIR__) . '/vendor/autoload.php');
require_once dirname(__DIR__) . '/src/LiveActivities.php';

function surface_native_call(string $plugin, string $op, string $payload): string
{
    if ($plugin !== 'live_activities' || $op === 'poll') {
        throw new LogicException('Unexpected route');
    }
    json_decode($payload, true, flags: JSON_THROW_ON_ERROR);
    return '{"ok":true,"value":null}';
}

LiveActivities::start('Delivery', 0.2);
try {
    LiveActivities::update('', 'Demo', 2);
    throw new LogicException('Invalid input accepted');
} catch (InvalidArgumentException) {
}

echo "LiveActivities contract passed\n";
