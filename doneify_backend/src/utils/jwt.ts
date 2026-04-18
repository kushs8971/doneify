import jwt, { SignOptions } from "jsonwebtoken";
import { IUser } from "../models/User";

export const generateAccessToken = (user: IUser) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) throw new Error("JWT_SECRET is not set in env");
  return jwt.sign({ id: user._id, email: user.email }, secret, {
    expiresIn: Number(process.env.JWT_EXPIRES_IN_SECONDS) || 900,
  });
};

export const generateRefreshToken = (user: IUser) => {
  const secret = process.env.REFRESH_TOKEN_SECRET;
  if (!secret) throw new Error("REFRESH_TOKEN_SECRET is not set in env");
  return jwt.sign({ id: user._id, email: user.email }, secret, {
    expiresIn: Number(process.env.REFRESH_TOKEN_EXPIRES_IN_SECONDS) || 604800,
  });
};

export const verifyAccessToken = (token: string) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) throw new Error("JWT_SECRET is not set in env");
  return jwt.verify(token, secret);
};

export const verifyRefreshToken = (token: string) => {
  const secret = process.env.REFRESH_TOKEN_SECRET;
  if (!secret) throw new Error("REFRESH_TOKEN_SECRET is not set in env");
  return jwt.verify(token, secret);
};
