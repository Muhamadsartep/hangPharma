import { Router } from 'express';
import { getActor, idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { hashPassword } from '../auth/password.js';
import { createUserSchema, deleteUserQuerySchema, listUsersQuerySchema, updatePermissionsSchema, updateUserSchema } from './users.schemas.js';
import { createUser, deleteUser, getUser, listUsers, updateUser } from './users.service.js';
export const usersRouter = Router();
usersRouter.use(requirePermission('MANAGE_USERS'));
usersRouter.get('/', async (req, res) => {
    const query = listUsersQuerySchema.parse(req.query);
    res.json(await listUsers(query));
});
usersRouter.get('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await getUser(id));
});
usersRouter.post('/', requireIdempotencyKey, async (req, res) => {
    const { password, ...input } = createUserSchema.parse(req.body);
    const passwordHash = await hashPassword(password);
    // The plaintext password is excluded from the idempotency fingerprint so no fast hash of it is persisted.
    await runIdempotent(req, res, 'users.create', async (tx) => ({ status: 201, body: await createUser(tx, { ...input, passwordHash }) }), input);
});
usersRouter.patch('/:id/permissions', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const { version, permissions } = updatePermissionsSchema.parse(req.body);
    res.json(await updateUser(getActor(req), id, { version, permissions }, null));
});
usersRouter.patch('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const { password, ...input } = updateUserSchema.parse(req.body);
    const passwordHash = password === undefined ? null : await hashPassword(password);
    res.json(await updateUser(getActor(req), id, input, passwordHash));
});
usersRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const { version } = deleteUserQuerySchema.parse(req.query);
    await deleteUser(getActor(req), id, version);
    res.status(204).end();
});
