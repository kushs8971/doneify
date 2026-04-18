import { Request, Response } from "express";
import { User } from "../models/User";
import { successResponse, errorResponse } from "../utils/response";
import { formatUser } from "../utils/formatUser";
import { getTodoCounts } from "../services/taskService";

export const getUserDetails = async (req: Request, res: Response) => {
  try {
    const userId = (req as any).user?.id;

    if (!userId) {
      return errorResponse(res, "Unauthorized", 401);
    }

    const user = await User.findById(userId);

    if (!user) {
      return errorResponse(res, "User not found", 404);
    }

    const todoCounts = await getTodoCounts(userId);

    return successResponse(
      res,
      {
        user: formatUser(user),
        todoCounts,
      },
      "User details fetched successfully",
      200
    );
  } catch (error) {
    return errorResponse(res, "Something went wrong", 500);
  }
};
