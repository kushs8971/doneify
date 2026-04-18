import { Router } from "express";
import { signup, login, refreshToken } from "../controllers/authControllers";
import { asyncHandler } from "../utils/asyncHandler";

const router = Router();

router.post("/signup", asyncHandler(signup));
router.post("/login", asyncHandler(login));
router.post("/refresh-token", asyncHandler(refreshToken));

export default router;
