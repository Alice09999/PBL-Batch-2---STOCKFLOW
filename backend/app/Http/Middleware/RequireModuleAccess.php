<?php

namespace App\Http\Middleware;

use App\Support\RbacMatrix;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RequireModuleAccess
{
    public function handle(Request $request, Closure $next, string $module, string $level = 'view'): Response
    {
        $user = $request->user();
        if (!$user || !$user->is_active) {
            return response()->json(['message' => 'Unauthenticated or inactive account.'], 401);
        }

        if (!RbacMatrix::canAccess($user->role, $module, $level)) {
            return response()->json([
                'message' => "Forbidden: role '{$user->role}' lacks '{$level}' access to module '{$module}'.",
            ], 403);
        }

        return $next($request);
    }
}
