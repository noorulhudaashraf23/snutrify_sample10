import express from "express";
import dotenv from "dotenv";
import cors from "cors";

import ingredientsRoutes from "./routes/ingredientsRoutes.js";
import nutritionRoutes from "./routes/nutritionRoutes.js";
import allergenRoutes from "./routes/allergenRoutes.js";

dotenv.config();

const app = express();

app.use(cors());
app.use(express.json());

// Routes
app.use("/api/ingredients", ingredientsRoutes);
app.use("/api/nutrition", nutritionRoutes);
app.use("/api/allergens", allergenRoutes);

app.get("/", (req, res) => {
  res.send("Backend running");
});

app.listen(process.env.PORT, () => {
  console.log(`Server running on port ${process.env.PORT}`);
});