
const express = require('express')
const db = require('../utils/dbConnection')
const { success, error } = require('../utils/apiResponse')
const bcrypt = require('bcrypt')
const jwt = require('jsonwebtoken')

const router = express.Router()

// POST /auth/login
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body

        if (!email || !password) {
            return res.json(error('Email and password are required'))
        }

        // Find user by email
        const sql = 'SELECT * FROM users WHERE email = ?'
        const [rows] = await db.execute(sql, [email])

        if (rows.length === 0) {
            return res.json(error('Invalid email or password'))
        }

        const user = rows[0]

        // Check account status
        if (user.status !== 'active') {
            return res.json(error('Your account is inactive'))
        }

        // Compare password
        const isPasswordValid = await bcrypt.compare(
            password,
            user.password
        )

        if (!isPasswordValid) {
            return res.json(error('Invalid email or password'))
        }

        // Generate JWT token
        const token = jwt.sign(
            {
                staff_id: user.staff_id,
                role: user.role
            },
            process.env.JWT_SECRET,
            { expiresIn: '1h' }
        )

        // Send successful response
        res.json(success({
            message: 'Login successful',
            token: token,
            staff_id: user.staff_id,
            name: user.name,
            email: user.email,
            role: user.role
        }))

    } catch (err) {
        console.log(err)
        res.json(error('Something went wrong during login'))
    }
})

module.exports = router
