const express = require('express');
const router = express.Router();
const Recipe = require('../models/Recipe');
const auth = require('../middleware/auth');

// POST /api/recipes
// Query param: category (e.g., /api/recipes?category=tatli)
router.get('/', async (req, res) => {
    try {
        const { category, search } = req.query;
        let query = {};
        if (category) {
            // Regex search for category case-insensitive
            query.category = { $regex: new RegExp(`^${category}$`, 'i') };
        }
        if (search) {
            query.title = { $regex: new RegExp(search, 'i') };
        }


        const recipes = await Recipe.find(query).populate('author', 'name').sort({ createdAt: -1 });
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ message: 'Server error' });
    }
});

// GET /api/recipes/:id
router.get('/:id', async (req, res) => {
    try {
        const recipe = await Recipe.findById(req.params.id).populate('author', 'name');
        if (!recipe) {
            return res.status(404).json({ message: 'Recipe not found' });
        }
        res.json(recipe);
    } catch (err) {
        res.status(500).json({ message: 'Server error' });
    }
});

// POST /api/recipes (Add Recipe)
router.post('/', auth, async (req, res) => {
    try {
        const { title, category, ingredients, steps, duration, servings, image } = req.body;
        const recipe = new Recipe({
            title,
            category,
            ingredients,
            steps,
            duration,
            servings,
            image,
            author: req.user.id
        });
        await recipe.save();
        res.status(201).json(recipe);
    } catch (err) {
        console.error('Create recipe error:', err);
        res.status(500).json({ message: 'Server error' });
    }
});

module.exports = router;
