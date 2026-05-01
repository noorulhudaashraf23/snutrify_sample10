import express from "express";
import { checkAllergens } from "../controllers/allergenController.js";

const router = express.Router();

router.post("/", checkAllergens);

export default router;