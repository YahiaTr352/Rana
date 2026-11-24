<?php

namespace App\Utility;

final class Combinations
{
    public static function makeCombinations(array $options): array
    {
        $result = [[]];

        foreach ($options as $key => $values) {
            $next = [];
            foreach ($result as $combination) {
                foreach ($values as $value) {
                    $next[] = array_merge($combination, [$key => $value]);
                }
            }
            $result = $next;
        }

        return $result ?: [[]];
    }
}
