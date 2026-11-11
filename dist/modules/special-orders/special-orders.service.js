import { prisma } from '../../db/client.js';
import { notFound } from '../../lib/errors.js';
const specialOrderSelect = {
    id: true,
    itemName: true,
    notes: true,
    status: true,
    createdBy: true,
    createdAt: true,
    updatedAt: true,
    creator: {
        select: {
            id: true,
            email: true,
            role: true,
        },
    },
};
const serializeSpecialOrder = (row) => ({
    id: row.id,
    itemName: row.itemName,
    notes: row.notes,
    status: row.status,
    createdBy: row.creator
        ? {
            id: row.creator.id,
            email: row.creator.email,
            role: row.creator.role,
        }
        : null,
    createdAt: row.createdAt.toISOString(),
    updatedAt: row.updatedAt.toISOString(),
});
export async function listSpecialOrders(query) {
    const where = {};
    if (query.status) {
        where.status = query.status;
    }
    if (query.q) {
        where.OR = [
            { itemName: { contains: query.q, mode: 'insensitive' } },
            { notes: { contains: query.q, mode: 'insensitive' } },
        ];
    }
    const rows = await prisma.specialOrder.findMany({
        where,
        select: specialOrderSelect,
        orderBy: [{ updatedAt: 'desc' }, { id: 'desc' }],
    });
    return rows.map(serializeSpecialOrder);
}
export async function getSpecialOrder(id) {
    const row = await prisma.specialOrder.findUnique({
        where: { id },
        select: specialOrderSelect,
    });
    if (!row)
        throw notFound('Special order');
    return serializeSpecialOrder(row);
}
export async function createSpecialOrder(actor, input) {
    const row = await prisma.specialOrder.create({
        data: {
            itemName: input.itemName,
            notes: input.notes ?? null,
            status: input.status,
            createdBy: actor.id,
        },
        select: specialOrderSelect,
    });
    return serializeSpecialOrder(row);
}
export async function updateSpecialOrder(id, input) {
    const existing = await prisma.specialOrder.findUnique({ where: { id } });
    if (!existing)
        throw notFound('Special order');
    const row = await prisma.specialOrder.update({
        where: { id },
        data: {
            ...(input.itemName !== undefined ? { itemName: input.itemName } : {}),
            ...(input.notes !== undefined ? { notes: input.notes } : {}),
            ...(input.status !== undefined ? { status: input.status } : {}),
            updatedAt: new Date(),
        },
        select: specialOrderSelect,
    });
    return serializeSpecialOrder(row);
}
export async function updateSpecialOrderStatus(id, input) {
    const existing = await prisma.specialOrder.findUnique({ where: { id } });
    if (!existing)
        throw notFound('Special order');
    const row = await prisma.specialOrder.update({
        where: { id },
        data: {
            status: input.status,
            updatedAt: new Date(),
        },
        select: specialOrderSelect,
    });
    return serializeSpecialOrder(row);
}
export async function deleteSpecialOrder(id) {
    const existing = await prisma.specialOrder.findUnique({ where: { id } });
    if (!existing)
        throw notFound('Special order');
    await prisma.specialOrder.delete({
        where: { id },
    });
    return { success: true };
}
