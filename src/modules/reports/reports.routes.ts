import { Router } from 'express';
import { requirePermission } from '../../middleware/auth.js';
import {
  getPoStatusDistribution,
  getReportKpis,
  getSupplierStats,
  getTopProducts,
} from './reports.service.js';

export const reportsRouter = Router();

reportsRouter.use(requirePermission('VIEW_REPORTS'));

reportsRouter.get('/kpis', async (_req, res) => {
  res.json(await getReportKpis());
});

reportsRouter.get('/top-products', async (_req, res) => {
  res.json(await getTopProducts());
});

reportsRouter.get('/po-status', async (_req, res) => {
  res.json(await getPoStatusDistribution());
});

reportsRouter.get('/supplier-stats', async (_req, res) => {
  res.json(await getSupplierStats());
});

