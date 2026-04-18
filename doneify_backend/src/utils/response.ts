import { Response } from "express";

export const successResponse = (
  res: Response,
  data: unknown = {},
  message: string = "Success",
  statusCode: number = 200
) => {
  return res.status(statusCode).json({
    status: "success",
    code: statusCode,
    message,
    data,
  });
};

export const errorResponse = (
  res: Response,
  message: string = "Something went wrong",
  statusCode: number = 500,
  error: unknown = null
) => {
  const response: any = {
    status: "error",
    code: statusCode,
    message,
  };

  if (error !== null) {
    response.error = error;
  }

  return res.status(statusCode).json(response);
};

export const emptyResponse = (res: Response) => {
  return res.status(400).json({
    status: "error",
    code: 400,
    message: "Required fields are missing",
  });
};
