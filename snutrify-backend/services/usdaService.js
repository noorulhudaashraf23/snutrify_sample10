import axios from "axios";

export const getUSDAData = async (ingredients) => {
  try {
    const query = ingredients.join(" ");

    const res = await axios.get(
      "https://api.nal.usda.gov/fdc/v1/foods/search",
      {
        params: {
          api_key: process.env.USDA_API_KEY,
          query
        }
      }
    );

    if (!res.data.foods.length) return null;

    return {
      calories: res.data.foods[0].foodNutrients[0]?.value || 0
    };

  } catch {
    return null;
  }
};