import type { Prisma } from '@prisma/client';
import { prisma } from '../../db/client.js';
import type { SpecialOrderStatus } from '../../db/types.js';
import { notFound } from '../../lib/errors.js';
import type { Actor } from '../../lib/http.js';
import type {
  CreateSpecialOrderInput,
  ListSpecialOrdersQuery,
  UpdateSpecialOrderInput,
  UpdateSpecialOrderStatusInput,
} from './special-orders.schemas.js';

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
} satisfies Prisma.SpecialOrderSelect;

type RawSpecialOrderRow = Prisma.SpecialOrderGetPayload<{ select: typeof specialOrderSelect }>;

const serializeSpecialOrder = (row: RawSpecialOrderRow) => ({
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

export async function listSpecialOrders(query: ListSpecialOrdersQuery) {
  const where: Prisma.SpecialOrderWhereInput = {};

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

export async function getSpecialOrder(id: string) {
  const row = await prisma.specialOrder.findUnique({
    where: { id },
    select: specialOrderSelect,
  });

  if (!row) throw notFound('Special order');
  return serializeSpecialOrder(row);
}

export async function createSpecialOrder(actor: Actor, input: CreateSpecialOrderInput) {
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

export async function updateSpecialOrder(id: string, input: UpdateSpecialOrderInput) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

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

export async function updateSpecialOrderStatus(id: string, input: UpdateSpecialOrderStatusInput) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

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

export async function deleteSpecialOrder(id: string) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

  await prisma.specialOrder.delete({
    where: { id },
  });

  return { success: true };
}
