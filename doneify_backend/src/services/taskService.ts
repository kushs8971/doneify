import mongoose from "mongoose";
import { Priority, Task } from "../models/Task";

export const getTodoCounts = async (userId: string) => {
  type CountResult = {
    _id: Priority;
    count: number;
  };

  const counts = await Task.aggregate<CountResult>([
    {
      $match: {
        user: new mongoose.Types.ObjectId(userId),
      },
    },
    {
      $group: {
        _id: "$priority",
        count: { $sum: 1 },
      },
    },
  ]);

  const result: Record<Priority, number> = {
    [Priority.HIGH]: 0,
    [Priority.MEDIUM]: 0,
    [Priority.LOW]: 0,
    [Priority.NONE]: 0,
  };

  counts.forEach((item) => {
    result[item._id] = item.count;
  });

  return result;
};
