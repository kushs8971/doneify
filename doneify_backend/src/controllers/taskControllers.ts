import { NextFunction, Request, Response } from "express";
import {
  emptyResponse,
  errorResponse,
  successResponse,
} from "../utils/response";
import { TaskBody, GetAllTasksQuery } from "../types/task_body";
import { Task } from "../models/Task";
import mongoose from "mongoose";
import { Priority } from "../models/Task";

export const createTask = async (
  req: Request<{}, {}, TaskBody>,
  res: Response
) => {
  const { name, description, priority, dueDate } = req.body || {};

  if (!name || !description || !priority || !dueDate) {
    return emptyResponse(res);
  }

  if (!Object.values(Priority).includes(priority as Priority)) {
    return errorResponse(
      res,
      `Invalid priority. Must be one of: ${Object.values(Priority).join(", ")}`,
      400
    );
  }

  const parsedDate = new Date(dueDate);

  if (isNaN(parsedDate.getTime())) {
    return errorResponse(res, "Invalid Due Date", 400);
  }

  const today = new Date();
  today.setHours(0, 0, 0, 0);

  if (parsedDate < today) {
    return errorResponse(res, "Due Date Cannot Be In The Past", 400);
  }

  const task = await Task.create({
    name,
    description,
    priority,
    dueDate: parsedDate,
    user: (req as any).user.id,
  });

  return successResponse(res, task, "Task Created Successfully", 201);
};

export const deleteTask = async (
  req: Request<{ id: string }>,
  res: Response,
  next: NextFunction
) => {
  const { id } = req.params;

  if (!id) return emptyResponse(res);

  if (!mongoose.Types.ObjectId.isValid(id)) {
    return errorResponse(res, "Invalid Task ID", 400);
  }

  const task = await Task.findOneAndDelete({
    _id: id,
    user: (req as any).user.id,
  });

  if (!task) {
    return errorResponse(res, "Task Not Found", 404);
  }

  return successResponse(res, null, "Task Deleted Successfully", 204);
};

export const getTaskById = async (
  req: Request<{ id: string }>,
  res: Response
) => {
  const { id } = req.params;

  if (!mongoose.Types.ObjectId.isValid(id)) {
    return errorResponse(res, "Invalid Task ID", 400);
  }

  const task = await Task.findOne({
    _id: id,
    user: (req as any).user.id,
  });

  if (!task) {
    return errorResponse(res, "Task Not Found", 404);
  }

  return successResponse(res, task, "Task Fetched Successfully");
};

export const updateTask = async (
  req: Request<{ id: string }, {}, Partial<TaskBody>>,
  res: Response
) => {
  const { id } = req.params;
  const updates = req.body;

  if (!mongoose.Types.ObjectId.isValid(id)) {
    return errorResponse(res, "Invalid Task ID", 400);
  }

  if (updates.priority) {
    if (!Object.values(Priority).includes(updates.priority as Priority)) {
      return errorResponse(
        res,
        `Invalid priority. Must be one of: ${Object.values(Priority).join(
          ", "
        )}`,
        400
      );
    }
  }

  if (updates.dueDate) {
    const parsedDate = new Date(updates.dueDate);

    if (isNaN(parsedDate.getTime())) {
      return errorResponse(res, "Invalid Due Date", 400);
    }

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    if (parsedDate < today) {
      return errorResponse(res, "Due Date Cannot Be In The Past", 400);
    }

    updates.dueDate = parsedDate as any;
  }

  const task = await Task.findOneAndUpdate(
    {
      _id: id,
      user: (req as any).user.id,
    },
    updates,
    { new: true }
  );

  if (!task) {
    return errorResponse(res, "Task Not Found", 404);
  }

  return successResponse(res, task, "Task Updated Successfully");
};

export const getAllTasks = async (
  req: Request<{}, {}, {}, GetAllTasksQuery>,
  res: Response
) => {
  try {
    const {
      priority,
      search,
      startDate,
      endDate,
      page = "1",
      limit = "10",
    } = req.query;

    const filter: any = {
      user: (req as any).user.id,
    };

    if (search) {
      filter.$or = [
        { name: { $regex: search, $options: "i" } },
        { description: { $regex: search, $options: "i" } },
      ];
    }

    if (priority) {
      if (!Object.values(Priority).includes(priority as Priority)) {
        return errorResponse(
          res,
          `Invalid priority. Must be one of: ${Object.values(Priority).join(
            ", "
          )}`,
          400
        );
      }
      filter.priority = priority;
    }

    if (startDate || endDate) {
      filter.dueDate = {};

      if (startDate) {
        const start = new Date(startDate as string);
        if (isNaN(start.getTime())) {
          return errorResponse(res, "Invalid startDate", 400);
        }
        start.setHours(0, 0, 0, 0);
        filter.dueDate.$gte = start;
      }

      if (endDate) {
        const end = new Date(endDate as string);
        if (isNaN(end.getTime())) {
          return errorResponse(res, "Invalid endDate", 400);
        }
        end.setHours(23, 59, 59, 999);
        filter.dueDate.$lte = end;
      }
    }

    const pageNumber = Math.max(parseInt(page as string, 10), 1);
    const limitNumber = Math.max(parseInt(limit as string, 10), 1);
    const skip = (pageNumber - 1) * limitNumber;

    const [tasks, total] = await Promise.all([
      Task.find(filter).sort({ createdAt: -1 }).skip(skip).limit(limitNumber),

      Task.countDocuments(filter),
    ]);

    if (!tasks.length) {
      return successResponse(
        res,
        {
          tasks: [],
          pagination: {
            total: 0,
            page: pageNumber,
            limit: limitNumber,
            totalPages: 0,
          },
        },
        "No tasks found"
      );
    }

    return successResponse(
      res,
      {
        tasks,
        pagination: {
          total,
          page: pageNumber,
          limit: limitNumber,
          totalPages: Math.ceil(total / limitNumber),
        },
      },
      "Tasks Fetched Successfully"
    );
  } catch (error) {
    console.error("Error in getAllTasks:", error);
    return errorResponse(res, "Internal Server Error", 500);
  }
};
