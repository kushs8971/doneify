import { Priority } from "../models/Task";

export interface TaskBody {
  name: string;
  description?: string;
  priority?: Priority;
  dueDate?: string;
}

export interface GetAllTasksQuery {
  priority?: string;
  search?: string;
  startDate?: string;
  endDate?: string;
  page?: string;
  limit?: string;
}
