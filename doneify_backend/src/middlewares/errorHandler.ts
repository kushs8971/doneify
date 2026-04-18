import { Request, Response, NextFunction } from "express";

export const errorHandler = (
  err: any,
  req: Request,
  res: Response,
  next: NextFunction
) => {
  console.error("ERROR 💥:", err);

  let message = err.message || "Internal Server Error";
  let statusCode = err.statusCode || 500;
  let errorStack = err.stack || null;

  if (err.name === "JsonWebTokenError") {
    message = "Invalid token";
    statusCode = 401;
    errorStack = "Invalid token";
  }

  if (err.name === "TokenExpiredError") {
    message = "Token expired";
    statusCode = 401;
    errorStack = "Token expired";
  }

  res.status(statusCode).json({
    status: "error",
    code: statusCode,
    message: message,
  });
};
