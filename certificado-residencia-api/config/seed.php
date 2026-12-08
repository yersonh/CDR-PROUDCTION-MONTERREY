<?php

// Se lee por config() porque en producción env() devuelve null tras config:cache
return [
    'password' => env('SEED_PASSWORD'),
];
