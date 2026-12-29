const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')
const jwt = require('jsonwebtoken')
require('dotenv').config()
const {authenticate,authorize} = require('../utils/authenticate')
const bcrypt = require('bcrypt')

const router = express.Router()


router.post('/login', async (req, res) => {
    const { email, password } = req.body
    const sql = "SELECT * FROM users WHERE email = ?"
    const [rows] = await db.execute(sql, [email])
    if (rows.length === 0) {
        res.json(error("Invalid email or password"))
        return 
    }

    const user = rows[0]
    const encpass = user.password
    const isMatched = await bcrypt.compare(password, encpass)
    if(isMatched) {
        const token = jwt.sign({userId: user.staff_id, role: user.role}, process.env.JWT_SECRET)
            res.json(success({msg:"Login Successful",userId: user.staff_id,name: user.name,email: user.email,role: user.role,token}))    
    } else
        res.json(error("Invalid email or password"))
    
})

router.patch("/changepasswd/:newpasswd", authenticate, async(req, res) => {
    const sql = "UPDATE users SET password=? WHERE staff_id=?"
    const encPasswd = await bcrypt.hash(req.params.newpasswd, 10)
    const [results] = await db.execute(sql, [encPasswd, req.user.userId])
    res.json(success(`Password changed: ${results.affectedRows}`))
})

module.exports = router