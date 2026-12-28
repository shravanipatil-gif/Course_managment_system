
const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')

const router = express.Router()

router.get('/', (req, res) => {

    res.json({
        message: "Server started successfully"
    })

})

module.exports = router