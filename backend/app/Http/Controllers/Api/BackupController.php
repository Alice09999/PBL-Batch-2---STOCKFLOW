<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\BackupService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class BackupController extends Controller
{
    public function __construct(private readonly BackupService $backupService)
    {
    }

    public function index(): JsonResponse
    {
        return response()->json([
            'backups' => $this->backupService->listBackups(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $meta = $this->backupService->createBackup($request->user(), $request);

        return response()->json($meta, 201);
    }

    public function verify(string $filename): JsonResponse
    {
        return response()->json($this->backupService->verifyBackup($filename));
    }

    public function download(string $filename): BinaryFileResponse
    {
        $safe = basename($filename);
        $path = $this->backupService->backupDir() . DIRECTORY_SEPARATOR . $safe;
        abort_unless(is_file($path) && str_ends_with($safe, '.sql'), 404);

        return response()->download($path, $safe);
    }
}
