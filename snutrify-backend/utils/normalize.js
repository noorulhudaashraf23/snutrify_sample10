export const normalizeIngredients = (ingredients) => {
  return ingredients
    .map(i => i.toLowerCase().trim())
    .sort()
    .join(",");
};