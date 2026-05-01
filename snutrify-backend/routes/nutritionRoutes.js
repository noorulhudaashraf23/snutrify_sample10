import express from "express";
import { getNutrition } from "../controllers/nutritionController.js";

const router = express.Router();

router.post("/", getNutrition);

export default router;