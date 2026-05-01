import client from "../services/openaiService.js";

export const checkAllergens = async (req, res) => {
  try {
    const { ingredients, allergies } = req.body;

    const response = await client.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "user",
          content: `User allergies: ${allergies}.
          Check these ingredients: ${ingredients}.
          Tell which are dangerous and why.`
        }
      ]
    });

    res.json({
      message: response.choices[0].message.content
    });

  } catch {
    res.status(500).json({ error: "Allergen check failed" });
  }
};