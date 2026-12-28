const jwt = require('jsonwebtoken')
require('dotenv').config()

const {success, error } = require('./apiResponse')

const authenticate = (req, res, next) => {
    const token = req.headers.authorization?.split(" ")[1]

    if (!token) {
        res.json(error("Invalid token"))
        return
    }

    try {
        req.user = jwt.verify(token,process.env.JWT_SECRET)
        console.log("new req:",req.url,"by user",req.user)
        next()

    } catch (err) {
        res.json(error("Invalid or expired token"))
    }
}

module.exports = { authenticate }