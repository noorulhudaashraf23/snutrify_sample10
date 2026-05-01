import express from "express";
import { generateIngredients } from "../controllers/ingredientsController.js";

const router = express.Router();

router.post("/", generateIngredients);

export default router;