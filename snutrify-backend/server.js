import dotenv from "dotenv";
dotenv.config();

import express from "express";
import cors from "cors";

import ingredientsRoutes from "./routes/ingredientsRoutes.js";
import nutritionRoutes from "./routes/nutritionRoutes.js";
import allergenRoutes from "./routes/allergenRoutes.js";

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.use("/api/ingredients", ingredientsRoutes);
app.use("/api/nutrition", nutritionRoutes);
app.use("/api/allergens", allergenRoutes);

// Test route
app.get("/", (req, res) => {
  res.send("Backend running");
});

// Use fallback port
const PORT = process.env.PORT || 5000;

// temporary       
console.log("OPENAI:", process.env.OPENAI_API_KEY);
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});