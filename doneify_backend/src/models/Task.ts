import mongoose, { Schema, Document } from "mongoose";

export enum Priority {
  HIGH = "High",
  MEDIUM = "Medium",
  LOW = "Low",
  NONE = "None",
}

export interface ITask extends Document {
  name: string;
  description?: string;
  priority: Priority;
  dueDate?: Date;
  user: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

const taskSchema = new Schema<ITask>(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },

    description: {
      type: String,
      default: "",
      trim: true,
    },

    priority: {
      type: String,
      enum: Object.values(Priority),
      default: Priority.NONE,
    },

    dueDate: {
      type: Date,
    },

    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
  },
  {
    timestamps: true,
  }
);

export const Task = mongoose.model<ITask>("Task", taskSchema);
