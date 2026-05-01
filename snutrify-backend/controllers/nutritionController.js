import db from "../config/firebase.js";
import { normalizeIngredients } from "../utils/normalize.js";
import { getUSDAData } from "../services/usdaService.js";
import { getEdamamData } from "../services/edamamService.js";

export const getNutrition = async (req, res) => {
  try {
    const { ingredients } = req.body;

    const key = normalizeIngredients(ingredients);

    // 🔹 CACHE CHECK
    const doc = await db.collection("foodCache").doc(key).get();

    if (doc.exists) {
      return res.json(doc.data());
    }

    // 🔹 USDA
    let nutrition = await getUSDAData(ingredients);

    // 🔹 FALLBACK
    if (!nutrition) {
      nutrition = await getEdamamData(ingredients);
    }

    // 🔹 SAVE
    await db.collection("foodCache").doc(key).set(nutrition);

    return res.json(nutrition);

  } catch (error) {
    res.status(500).json({ error: "Nutrition failed" });
  }
};