import client from "../services/openaiService.js";

export const generateIngredients = async (req, res) => {
  try {
    const { dish } = req.body;

    const response = await client.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "user",
          content: `List ingredients of ${dish} with quantities in grams. Return JSON array like [{"name":"rice","quantity":"100g"}]`
        }
      ]
    });

    const text = response.choices[0].message.content;

    res.json(JSON.parse(text));

  } catch {
    res.status(500).json({ error: "Failed to generate ingredients" });
  }
};