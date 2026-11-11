import { Router } from 'express';
import { getActor, idParamSchema } from '../../lib/http.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { createNoteSchema, listNotesQuerySchema, updateNoteSchema } from './notes.schemas.js';
import { createNote, deleteNote, listNotes, updateNote } from './notes.service.js';
export const notesRouter = Router();
notesRouter.use(requireRole(ROLES.ALL));
notesRouter.get('/', async (req, res) => {
    const query = listNotesQuerySchema.parse(req.query);
    res.json(await listNotes(getActor(req), query));
});
notesRouter.post('/', async (req, res) => {
    const input = createNoteSchema.parse(req.body);
    const note = await createNote(getActor(req), input);
    res.status(201).json(note);
});
notesRouter.patch('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = updateNoteSchema.parse(req.body);
    res.json(await updateNote(getActor(req), id, input));
});
notesRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    await deleteNote(getActor(req), id);
    res.status(204).end();
});
