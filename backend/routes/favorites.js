const express = require('express');
const router = express.Router();
const Favorite = require('../models/Favorite');
const auth = require('../middleware/auth');

// POST /api/favorites/:recipeId
// Add a recipe to favorites
router.post('/:recipeId', auth, async (req, res) => {
    try {
        const favorite = new Favorite({
            user: req.user.id,
            recipe: req.params.recipeId
        });
        await favorite.save();
        res.json({ message: 'Recipe added to favorites' });
    } catch (err) {
        if (err.code === 11000) {
            return res.status(400).json({ message: 'Already in favorites' });
        }
        res.status(500).json({ message: 'Server error' });
    }
});

// GET /api/favorites
router.get('/', auth, async (req, res) => {
    try {
        const favorites = await Favorite.find({ user: req.user.id }).populate('recipe');
        res.json(favorites);
    } catch (err) {
        res.status(500).json({ message: 'Server error' });
    }
});

// DELETE /api/favorites/:recipeId
router.delete('/:recipeId', auth, async (req, res) => {
    try {
        await Favorite.findOneAndDelete({ user: req.user.id, recipe: req.params.recipeId });
        res.json({ message: 'Removed from favorites' });
    } catch (err) {
        res.status(500).json({ message: 'Server error' });
    }
});

module.exports = router;
