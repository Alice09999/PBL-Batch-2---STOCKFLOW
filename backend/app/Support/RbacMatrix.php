<?php

namespace App\Support;

class RbacMatrix
{
    public const LEVEL_NONE = 'none';
    public const LEVEL_VIEW = 'view';
    public const LEVEL_FULL = 'full';

    /**
     * Authoritative server-side RBAC matrix (Role x Module).
     *
     * @var array<string, array<string, string>>
     */
    public const MATRIX = [
        'dashboard' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_FULL,
            'admin_gudang' => self::LEVEL_FULL,
            'purchasing' => self::LEVEL_FULL,
            'sales' => self::LEVEL_FULL,
            'finance' => self::LEVEL_FULL,
        ],
        'produk' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_NONE,
            'admin_gudang' => self::LEVEL_FULL,
            'purchasing' => self::LEVEL_VIEW,
            'sales' => self::LEVEL_VIEW,
            'finance' => self::LEVEL_NONE,
        ],
        'supplier' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_NONE,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_FULL,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
        'pelanggan' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_NONE,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_FULL,
            'finance' => self::LEVEL_NONE,
        ],
        'pembelian' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_FULL,
            'admin_gudang' => self::LEVEL_VIEW,
            'purchasing' => self::LEVEL_FULL,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
        'transfer_gudang' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_FULL,
            'admin_gudang' => self::LEVEL_FULL,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
        'persediaan' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_NONE,
            'admin_gudang' => self::LEVEL_FULL,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
        'retur' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_FULL,
            'admin_gudang' => self::LEVEL_FULL,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_FULL,
            'finance' => self::LEVEL_VIEW,
        ],
        'pembayaran' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_VIEW,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_VIEW,
            'sales' => self::LEVEL_VIEW,
            'finance' => self::LEVEL_FULL,
        ],
        'laporan' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_FULL,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_FULL,
        ],
        'audit' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_VIEW,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_VIEW,
        ],
        'backup' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_VIEW,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
        'users' => [
            'super_admin' => self::LEVEL_FULL,
            'owner' => self::LEVEL_NONE,
            'admin_gudang' => self::LEVEL_NONE,
            'purchasing' => self::LEVEL_NONE,
            'sales' => self::LEVEL_NONE,
            'finance' => self::LEVEL_NONE,
        ],
    ];

    public static function accessLevel(string $role, string $module): string
    {
        return self::MATRIX[$module][$role] ?? self::LEVEL_NONE;
    }

    public static function canAccess(string $role, string $module, string $required = self::LEVEL_VIEW): bool
    {
        $actual = self::accessLevel($role, $module);
        if ($required === self::LEVEL_FULL) {
            return $actual === self::LEVEL_FULL;
        }

        return in_array($actual, [self::LEVEL_VIEW, self::LEVEL_FULL], true);
    }

    public static function canApprove(string $role, string $type): bool
    {
        return match ($type) {
            'po' => in_array($role, ['super_admin', 'owner'], true),
            'transfer' => in_array($role, ['super_admin', 'owner', 'admin_gudang'], true),
            'retur' => in_array($role, ['super_admin', 'owner', 'finance'], true),
            default => in_array($role, ['super_admin', 'owner'], true),
        };
    }
}
