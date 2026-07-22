<?php

namespace Tests\Feature;

use Tests\TestCase;

class PingTest extends TestCase
{
    public function test_ping_returns_ok(): void
    {
        $response = $this->getJson('/ping');

        $response->assertStatus(200);
        $response->assertJson(['status' => 'ok']);
    }

    public function test_ping_is_rate_limited(): void
    {
        // Hit the ping route 10 times, all should succeed
        for ($i = 0; $i < 10; $i++) {
            $response = $this->getJson('/ping');
            $response->assertStatus(200);
        }

        // The 11th request should be rate limited
        $response = $this->getJson('/ping');
        $response->assertStatus(429);
    }
}
