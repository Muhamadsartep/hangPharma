import { prisma } from '../../db/client.js';
import { forbidden, notFound } from '../../lib/errors.js';
import type { Actor } from '../../lib/http.js';
import type { CreateNoteInput, ListNotesQuery, UpdateNoteInput } from './notes.schemas.js';

const userSelect = {
  id: true,
  email: true,
  role: true,
} as const;

export async function listNotes(actor: Actor, query: ListNotesQuery) {
  const isAdmin = actor.role.toUpperCase() === 'ADMIN';

  const where: {
    userId?: string;
    isCompleted?: boolean;
  } = {};

  if (isAdmin) {
    if (query.userId) {
      where.userId = query.userId;
    }
  } else {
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

export async function createNote(actor: Actor, input: CreateNoteInput) {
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

export async function updateNote(actor: Actor, id: string, input: UpdateNoteInput) {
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

export async function deleteNote(actor: Actor, id: string) {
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

