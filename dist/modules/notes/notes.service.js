import { prisma } from '../../db/client.js';
import { forbidden, notFound } from '../../lib/errors.js';
const userSelect = {
    id: true,
    email: true,
    role: true,
};
export async function listNotes(actor, query) {
    const isAdmin = actor.role.toUpperCase() === 'ADMIN';
    const where = {};
    if (isAdmin) {
        if (query.userId) {
            where.userId = query.userId;
        }
    }
    else {
        // Non-admins can only see their own notes
        where.userId = actor.id;
    }
    if (query.isCompleted !== undefined) {
        where.isCompleted = query.isCompleted;
    }
    return prisma.note.findMany({
        where,
        include: {
            user: {
                select: userSelect,
            },
        },
        orderBy: [{ isCompleted: 'asc' }, { createdAt: 'desc' }],
    });
}
export async function createNote(actor, input) {
    return prisma.note.create({
        data: {
            text: input.text,
            userId: actor.id,
        },
        include: {
            user: {
                select: userSelect,
            },
        },
    });
}
export async function updateNote(actor, id, input) {
    const note = await prisma.note.findUnique({
        where: { id },
    });
    if (!note) {
        throw notFound('Note');
    }
    const isAdmin = actor.role.toUpperCase() === 'ADMIN';
    if (!isAdmin && note.userId !== actor.id) {
        throw forbidden();
    }
    return prisma.note.update({
        where: { id },
        data: {
            ...(input.text !== undefined ? { text: input.text } : {}),
            ...(input.isCompleted !== undefined ? { isCompleted: input.isCompleted } : {}),
        },
        include: {
            user: {
                select: userSelect,
            },
        },
    });
}
export async function deleteNote(actor, id) {
    const note = await prisma.note.findUnique({
        where: { id },
    });
    if (!note) {
        throw notFound('Note');
    }
    const isAdmin = actor.role.toUpperCase() === 'ADMIN';
    if (!isAdmin && note.userId !== actor.id) {
        throw forbidden();
    }
    await prisma.note.delete({
        where: { id },
    });
}
