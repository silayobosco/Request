import { Router } from 'express';
import { RequestController } from '../controllers/request.controller';

export function createRequestRoutes(requestController: RequestController): Router {
  const router = Router();

  // Route to create a new hyper-local request
  router.post('/', requestController.createRequest);

  return router;
}
