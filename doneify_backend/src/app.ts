import express, { Application, Request, Response } from "express";
import cors from "cors";
import dotenv from "dotenv";
import mongoose from "mongoose";
import authRoutes from "./routes/authRoutes";
import { errorHandler } from "./middlewares/errorHandler";
import { authMiddleware } from "./middlewares/authMiddleware";
import taskRoutes from "./routes/taskRoutes";
import userRoutes from "./routes/userRoutes";

dotenv.config();

const app: Application = express();

app.use(cors());
app.use(express.json());

app.get("/health-check", (req: Request, res: Response) => {
  res.status(200).send("Server is Healthy 🥳🦋");
});
console.log("JWT_EXPIRES_IN_SECONDS:", process.env.JWT_EXPIRES_IN_SECONDS);

app.use("/api/auth", authRoutes);
app.use("/api/tasks", taskRoutes);
app.use("/api/user", userRoutes);
app.use(errorHandler);

const MONGO_URI = process.env.MONGO_URI || "mongodb://localhost:27017/doneify";

mongoose
  .connect(MONGO_URI)
  .then(() => console.log("Mongo DB Connected 🥳"))
  .catch((error) => console.log("Mongo DB Error ❌ ", error));

export default app;
