import { prisma } from '../../db/client.js';
export async function getReportKpis() {
    const [totalProducts, totalSuppliers, totalPurchaseOrders, pendingShortages, completedOrders] = await Promise.all([
        prisma.product.count({ where: { deletedAt: null } }),
        prisma.supplier.count({ where: { deletedAt: null } }),
        prisma.purchaseOrder.count(),
        prisma.purchaseRequest.count({ where: { status: 'Pending' } }),
        prisma.purchaseOrder.count({ where: { status: 'COMPLETED' } }),
    ]);
    return {
        totalProducts,
        totalSuppliers,
        totalPurchaseOrders,
        pendingShortages,
        completedOrders,
    };
}
export async function getTopProducts() {
    const topLines = await prisma.purchaseOrderLine.groupBy({
        by: ['itemId', 'itemName', 'tradeName'],
        _sum: {
            quantity: true,
        },
        _count: {
            id: true,
        },
        orderBy: {
            _sum: {
                quantity: 'desc',
            },
        },
        take: 10,
    });
    return topLines.map((row) => ({
        itemId: row.itemId,
        itemName: row.itemName,
        tradeName: row.tradeName,
        totalQuantity: Number(row._sum.quantity?.toFixed(2) ?? '0'),
        orderCount: row._count.id,
    }));
}
export async function getPoStatusDistribution() {
    const statusGroups = await prisma.purchaseOrder.groupBy({
        by: ['status'],
        _count: {
            id: true,
        },
    });
    const counts = {
        PENDING: 0,
        PARTIAL: 0,
        COMPLETED: 0,
    };
    for (const g of statusGroups) {
        if (g.status in counts) {
            counts[g.status] = g._count.id;
        }
    }
    const total = counts.PENDING + counts.PARTIAL + counts.COMPLETED;
    return {
        counts,
        total,
        breakdown: [
            {
                status: 'PENDING',
                label: 'Pending',
                count: counts.PENDING,
                percentage: total > 0 ? Math.round((counts.PENDING / total) * 100) : 0,
            },
            {
                status: 'PARTIAL',
                label: 'Partial',
                count: counts.PARTIAL,
                percentage: total > 0 ? Math.round((counts.PARTIAL / total) * 100) : 0,
            },
            {
                status: 'COMPLETED',
                label: 'Completed',
                count: counts.COMPLETED,
                percentage: total > 0 ? Math.round((counts.COMPLETED / total) * 100) : 0,
            },
        ],
    };
}
export async function getSupplierStats() {
    const supplierGroups = await prisma.purchaseOrder.groupBy({
        by: ['supplierId', 'supplierName'],
        _count: {
            id: true,
        },
        orderBy: {
            _count: {
                id: 'desc',
            },
        },
        take: 10,
    });
    const total = supplierGroups.reduce((acc, curr) => acc + curr._count.id, 0);
    return supplierGroups.map((s) => ({
        supplierId: s.supplierId,
        supplierName: s.supplierName,
        poCount: s._count.id,
        percentage: total > 0 ? Math.round((s._count.id / total) * 100) : 0,
    }));
}
