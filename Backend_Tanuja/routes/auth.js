const express = require('express')
const db = require('../utils/dbConnection')
const { success, error } = require('../utils/apiResponse')
const jwt = require('jsonwebtoken')
require('dotenv').config()
const {authenticate,authorize} = require('../utils/authenticate')


const router = express.Router()


router.post('/', async (req, res) => {
    const { email, password } = req.body
    const sql = "SELECT * FROM users WHERE email = ?"
    const [rows] = await db.execute(sql, [email])
    if (rows.length === 0) {
        res.json(error("Invalid email or password"))
        return 
    }

    const user = rows[0]
    if(user.password === password) {
        const token = jwt.sign({userId: user.staff_id, role: user.role}, process.env.JWT_SECRET)
            res.json(success({msg:"Login Successful",userId: user.staff_id,name: user.name,email: user.email,role: user.role,token}))    
    } else
        res.json(error("Invalid email or password"))
    
})


module.exports = router