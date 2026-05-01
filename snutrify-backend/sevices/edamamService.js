import axios from "axios";

export const getEdamamData = async (ingredients) => {
  try {
    const res = await axios.post(
      `https://api.edamam.com/api/nutrition-details?app_id=${process.env.EDAMAM_APP_ID}&app_key=${process.env.EDAMAM_API_KEY}`,
      {
        title: "Meal",
        ingr: ingredients
      }
    );

    return {
      calories: res.data.calories,
      protein: res.data.totalNutrients.PROCNT.quantity,
      fat: res.data.totalNutrients.FAT.quantity,
      carbs: res.data.totalNutrients.CHOCDF.quantity
    };

  } catch {
    return null;
  }
};