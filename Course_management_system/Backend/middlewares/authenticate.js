
const jwt = require('jsonwebtoken')
const { error } = require('../utils/apiResponse')

function authenticate(req, res, next) {
    try {
        // Get token from request header
        const authHeader = req.headers.authorization

        if (!authHeader) {
            return res.status(401).json(error('Token is required'))
        }

        // Check Bearer token format
        const token = authHeader.split(' ')[1]

        if (!authHeader.startsWith('Bearer ') || !token) {
            return res.status(401).json(error('Invalid token format'))
        }

        // Verify JWT token
        const decoded = jwt.verify(token, process.env.JWT_SECRET)

        // Store decoded user information
        req.user = decoded

        // Continue to the next middleware or route
        next()

    } catch (err) {
        return res.status(401).json(error('Invalid or expired token'))
    }
}

module.exports = authenticate
