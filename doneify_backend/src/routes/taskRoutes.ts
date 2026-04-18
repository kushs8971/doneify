import { Router } from "express";
import {
  createTask,
  deleteTask,
  getTaskById,
  updateTask,
  getAllTasks,
} from "../controllers/taskControllers";
import { asyncHandler } from "../utils/asyncHandler";
import { authMiddleware } from "../middlewares/authMiddleware";

const router = Router();

router.post("/", authMiddleware, asyncHandler(createTask));
router.get("/", authMiddleware, asyncHandler(getAllTasks));
router.get("/:id", authMiddleware, asyncHandler(getTaskById));
router.put("/:id", authMiddleware, asyncHandler(updateTask));
router.delete("/:id", authMiddleware, asyncHandler(deleteTask));

export default router;
