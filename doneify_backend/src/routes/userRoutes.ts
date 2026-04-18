import { Router } from "express";
import { getUserDetails } from "../controllers/userControllers";
import { asyncHandler } from "../utils/asyncHandler";
import { authMiddleware } from "../middlewares/authMiddleware";

const router = Router();

router.get("/me", authMiddleware, asyncHandler(getUserDetails));

export default router;
