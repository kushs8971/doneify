import { IUser } from "../models/User";

export const formatUser = (user: IUser) => ({
  id: user._id,
  name: user.name,
  email: user.email,
});
