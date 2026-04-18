import { Request, Response } from "express";
import { User } from "../models/User";
import {
  successResponse,
  errorResponse,
  emptyResponse,
} from "../utils/response";
import { SignupRequestBody, LoginRequestBody } from "../types/auth";
import bcrypt from "bcrypt";
import {
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
} from "../utils/jwt";
import { formatUser } from "../utils/formatUser";
import { getTodoCounts } from "../services/taskService";
import { isValidEmail } from "../validators/authValidators";

export const signup = async (
  req: Request<{}, {}, SignupRequestBody>,
  res: Response
) => {
  let { name, email, password } = req.body ?? {};

  if (!name || !email || !password) {
    return emptyResponse(res);
  }

  name = name.trim();
  email = email.trim().toLowerCase();
  password = password.trim();

  if (!isValidEmail(email)) {
    return errorResponse(res, "Invalid email format", 400);
  }

  if (password.length < 6) {
    return errorResponse(res, "Password must be at least 6 characters", 400);
  }

  const existingUser = await User.findOne({ email });
  if (existingUser) {
    return errorResponse(res, "Email Already Registered", 400);
  }

  const hashedPassword = await bcrypt.hash(password, 10);

  const user = new User({ name, email, password: hashedPassword });
  await user.save();

  const accessToken = generateAccessToken(user);
  const refreshToken = generateRefreshToken(user);

  const todoCounts = {
    High: 0,
    Medium: 0,
    Low: 0,
    None: 0,
  };

  return successResponse(
    res,
    {
      user: formatUser(user),
      accessToken,
      refreshToken,
      todoCounts,
    },
    "Registration Successful",
    201
  );
};

export const login = async (
  req: Request<{}, {}, LoginRequestBody>,
  res: Response
) => {
  const { email, password } = req.body ?? {};

  if (!email || !password) return emptyResponse(res);

  const user = await User.findOne({ email });
  if (!user) {
    return errorResponse(res, "Invalid Email Or Password", 400);
  }

  const isMatch = await bcrypt.compare(password, user.password);
  if (!isMatch) {
    return errorResponse(res, "Invalid Email Or Password", 400);
  }

  const accessToken = generateAccessToken(user);
  const refreshToken = generateRefreshToken(user);

  const todoCounts = await getTodoCounts(user._id.toString());

  return successResponse(
    res,
    {
      user: formatUser(user),
      accessToken,
      refreshToken,
      todoCounts,
    },
    "Login successful.",
    200
  );
};

export const refreshToken = async (req: Request, res: Response) => {
  const { refreshToken } = req.body ?? {};

  if (!refreshToken) return emptyResponse(res);

  const decoded = verifyRefreshToken(refreshToken) as {
    id: string;
    email: string;
  };

  const user = await User.findById(decoded.id);
  if (!user) {
    return errorResponse(res, "Invalid Refresh Token", 401);
  }

  const newAccessToken = generateAccessToken(user);
  const newRefreshToken = generateRefreshToken(user);

  return successResponse(
    res,
    {
      user: formatUser(user),
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    },
    "Token refreshed successfully",
    200
  );
};
